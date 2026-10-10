import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kitemmodels as KItemModels
import org.kde.plasma.private.brightnesscontrolplugin

Item {
    id: root

    implicitWidth: 372
    implicitHeight: 56

    // { displayName, brightness, maxBrightness } of the first display, or null.
    property var mainScreen: null

    readonly property real level: mainScreen && mainScreen.maxBrightness > 0
                                  ? mainScreen.brightness / mainScreen.maxBrightness : 0
    // While dragging, show the pointer position immediately instead of waiting
    // for the D-Bus round trip.
    property real pending: 0
    readonly property real shown: area.pressed ? pending : level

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

    Rectangle {
        id: track
        anchors.fill: parent
        radius: height / 2
        color: Kirigami.ColorUtils.tintWithAlpha(Kirigami.Theme.backgroundColor, Kirigami.Theme.textColor, 0.16)
        opacity: root.mainScreen ? 1 : 0.5
        clip: true

        Rectangle {
            id: fill
            height: parent.height
            width: Math.max(height, parent.width * root.shown)
            radius: height / 2
            color: Kirigami.Theme.highlightColor
        }

        PixelIcon {
            anchors.left: parent.left
            anchors.leftMargin: 16
            anchors.verticalCenter: parent.verticalCenter
            source: Qt.resolvedUrl("../icons/brightness-high.svg")
            size: 24
            color: Kirigami.Theme.highlightedTextColor
        }

        MouseArea {
            id: area
            anchors.fill: parent
            enabled: root.mainScreen !== null
            cursorShape: Qt.PointingHandCursor

            function apply(x) {
                root.pending = Math.max(0, Math.min(1, x / width));
                // Never allow 0: some panels go fully black and are hard to recover.
                const value = Math.max(1, Math.round(root.pending * root.mainScreen.maxBrightness));
                sbControl.setBrightness(root.mainScreen.displayName, value);
            }

            onPressed: mouse => apply(mouse.x)
            onPositionChanged: mouse => { if (pressed) apply(mouse.x); }
        }
    }

    Accessible.role: Accessible.Slider
    Accessible.name: i18n("Brightness")
}
