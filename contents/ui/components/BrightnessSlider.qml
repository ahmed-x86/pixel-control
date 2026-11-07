import QtQuick
import org.kde.kitemmodels as KItemModels
import org.kde.plasma.private.brightnesscontrolplugin

// Screen brightness (first display). Uses Plasma's own brightness plugin.
LevelSlider {
    id: root
    sliderId: "brightness"

    property int minPercent: 1
    property int stepPercent: 5

    // { displayName, brightness, maxBrightness } of the first display, or null.
    property var mainScreen: null

    readonly property real level: mainScreen && mainScreen.maxBrightness > 0
                                  ? mainScreen.brightness / mainScreen.maxBrightness : 0

    value: level
    wheelStep: stepPercent / 100
    iconSource: Qt.resolvedUrl("../icons/brightness-high.svg")
    label: i18n("Brightness")
    enabled: mainScreen !== null

    onMoved: v => {
        if (!mainScreen)
            return;
        // Never allow 0: some panels go fully black and are hard to recover.
        const floor = Math.max(1, Math.round(mainScreen.maxBrightness * minPercent / 100));
        sbControl.setBrightness(mainScreen.displayName,
                                Math.max(floor, Math.round(v * mainScreen.maxBrightness)));
    }

    ScreenBrightnessControl {
        id: sbControl
        isSilent: false
    }

    function updateScreen() {
        const model = sbControl.displays;
        if (!model || model.rowCount() <= 0) {
            mainScreen = null;
            return;
        }
        const nameRole = model.KItemModels.KRoleNames.role("displayName");
        const brightnessRole = model.KItemModels.KRoleNames.role("brightness");
        const maxRole = model.KItemModels.KRoleNames.role("maxBrightness");
        const idx = model.index(0, 0);
        mainScreen = {
            displayName: model.data(idx, nameRole),
            brightness: model.data(idx, brightnessRole),
            maxBrightness: model.data(idx, maxRole)
        };
    }

    Connections {
        target: sbControl.displays
        function onDataChanged() { root.updateScreen(); }
        function onModelReset() { root.updateScreen(); }
        function onRowsInserted() { root.updateScreen(); }
        function onRowsMoved() { root.updateScreen(); }
        function onRowsRemoved() { root.updateScreen(); }
    }

    Component.onCompleted: updateScreen()
}
