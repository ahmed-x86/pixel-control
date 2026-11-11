import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami
import org.kde.plasma.networkmanagement as PlasmaNM
import org.kde.bluezqt as BluezQt
import "components"

PlasmoidItem {
    id: root

    readonly property var cfg: Plasmoid.configuration

    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    Plasmoid.icon: cfg.compactIcon || "view-grid"
    toolTipMainText: i18n("Pixel Control")
    toolTipSubText: {
        const parts = [];
        if (audioAvailable)
            parts.push(volumeMuted ? i18n("Muted") : i18n("Volume %1%", volumePercent));
        if (batteryPresent)
            parts.push(i18n("Battery %1%", batteryPercent));
        if (micInUse)
            parts.push(i18n("Microphone in use"));
        return parts.join(" · ");
    }

    Registry { id: reg }

    // ---- System services -----------------------------------------------------
    PlasmaNM.NetworkStatus { id: networkStatus }
    PlasmaNM.Handler { id: nmHandler }
    PlasmaNM.EnabledConnections { id: nmConnections }
    readonly property var nmEnabled: nmConnections

    // Isolated: if one of these breaks on a future Plasma, only its tiles stop.
    Loader {
        id: powerLoader
        source: "components/PowerBackend.qml"
        onLoaded: item.active = Qt.binding(() => root.expanded)
    }
    Loader { id: dndLoader;   source: "components/DndBackend.qml" }

    AirplaneBackend {
        id: airplaneBackend
        networkHandler: nmHandler
        enabledConnections: nmConnections
        config: root.cfg
    }

    SystemBackend {
        id: systemBackend
        active: root.expanded
        nightLightTemperature: root.cfg.nightLightTemperature
        darkScheme: root.cfg.darkScheme
        lightScheme: root.cfg.lightScheme
        screenshotMode: root.cfg.screenshotMode
        recordMode: root.cfg.recordMode
        screenshotDelayMs: root.cfg.screenshotDelay
        confirmSession: root.cfg.confirmSession
    }

    AudioBackend {
        id: audioBackend
        active: root.expanded
        detailsActive: root.expanded && (root.currentPanel === "sound" || root.currentPanel === "volume" || root.currentPanel === "mic")
        activeInterval: root.cfg.audioPollActive
        idleInterval: root.cfg.audioPollIdle
        maxVolume: root.cfg.maxVolume
    }

    // The phone is only polled when something on screen needs it.
    readonly property bool phoneWanted:
        cfg.tileOrder.indexOf("kdeconnect") >= 0
        || cfg.sliderOrder.indexOf("phonevolume") >= 0
        || cfg.controlsSliders.indexOf("phonevolume") >= 0
        || cfg.headerIcons.indexOf("phone") >= 0

    KdeConnectBackend {
        id: kdeBackend
        wanted: root.phoneWanted
        active: root.expanded && (root.currentPanel === "kdeconnect" || root.phoneWanted)
        detailed: root.currentPanel === "kdeconnect"
    }

    // ---- Exposed state (used by TileGrid, header, compact view) ---------------------
    readonly property var system: systemBackend
    readonly property var airplane: airplaneBackend
    readonly property var audioItem: audioBackend
    readonly property var kde: kdeBackend
    readonly property var powerItem: powerLoader.item
    readonly property var dndItem: dndLoader.item

    readonly property bool batteryPresent: powerItem ? powerItem.batteryPresent : false
    readonly property int batteryPercent: powerItem ? powerItem.batteryPercent : 0
    readonly property bool batteryCharging: powerItem ? powerItem.batteryCharging : false
    readonly property bool profileAvailable: powerItem ? powerItem.profileAvailable : false
    readonly property bool profileBusy: powerItem ? powerItem.profileBusy : false
    readonly property string profile: powerItem ? powerItem.profile : ""

    readonly property bool wifiOn: nmConnections.wirelessEnabled
    readonly property bool bluetoothOn: BluezQt.Manager.bluetoothOperational

    readonly property bool dndOn: dndItem ? dndItem.active : false
    readonly property bool nightLightOn: systemBackend.nightLightOn
    readonly property bool darkModeOn: systemBackend.darkModeOn
    readonly property bool caffeineOn: systemBackend.caffeineOn
    readonly property bool recording: systemBackend.recording

    readonly property bool audioAvailable: audioBackend.available
    readonly property int volumePercent: audioBackend.volume
    readonly property bool volumeMuted: audioBackend.muted
    readonly property int micVolume: audioBackend.micVolume
    readonly property bool micMuted: audioBackend.micMuted
    readonly property bool micInUse: audioBackend.micInUse

    // ---- Navigation ----------------------------------------------------------------
    // "", wifi, bluetooth, sound, volume, mic, brightness, controls, kdeconnect, tray, power
    property string currentPanel: ""
    readonly property bool showAnyPanel: currentPanel !== ""

    function openPanel(name) { currentPanel = name === "audio" ? "sound" : name; }
    function closePanel() { currentPanel = ""; }

    function collapseIfWanted() {
        if (cfg.collapseAfterAction)
            root.expanded = false;
    }
    // Run an action; optionally close the popup afterwards (screenshots etc.).
    function runSystem(action, collapse) {
        action();
        if (collapse === true)
            collapseIfWanted();
    }

    function openConfigure() {
        const act = Plasmoid.internalAction("configure");
        if (act)
            act.trigger();
    }

    onExpandedChanged: function (expanded) {
        if (!expanded)
            root.currentPanel = "";
    }

    // ---- Connectivity helpers ------------------------------------------------------------
    readonly property string wifiSubtitle: {
        const active = networkStatus.activeConnections;
        if (active && active.length > 0)
            return active;
        return wifiOn ? i18n("Not connected") : i18n("Off");
    }

    readonly property string bluetoothSubtitle: {
        if (!BluezQt.Manager.bluetoothOperational)
            return i18n("Off");
        const devices = BluezQt.Manager.devices;
        for (let i = 0; i < devices.length; ++i) {
            if (devices[i].connected)
                return devices[i].name;
        }
        return i18n("On");
    }

    function setWifi(on) { nmHandler.enableWireless(on); }

    function toggleBluetooth() {
        const enable = !BluezQt.Manager.bluetoothOperational;
        BluezQt.Manager.bluetoothBlocked = !enable;
        BluezQt.Manager.adapters.forEach(function (adapter) {
            adapter.powered = enable;
        });
    }

    // ---- Compact representation (the panel / tray icon) ---------------------------------------
    compactRepresentation: Component {
        MouseArea {
            id: compact
            hoverEnabled: true
            acceptedButtons: Qt.LeftButton | Qt.MiddleButton
            Layout.minimumWidth: Kirigami.Units.iconSizes.small
            Layout.minimumHeight: Kirigami.Units.iconSizes.small

            Accessible.role: Accessible.Button
            Accessible.name: root.toolTipMainText

            onClicked: mouse => {
                if (mouse.button === Qt.MiddleButton) {
                    if (root.cfg.compactMiddleMute && root.audioAvailable)
                        root.audioItem.toggleMute();
                } else {
                    root.expanded = !root.expanded;
                }
            }
            property real wheelAcc: 0
            onWheel: wheel => {
                if (!root.cfg.compactScrollVolume || !root.audioAvailable)
                    return;
                const dy = wheel.angleDelta.y;
                if (dy === 0)
                    return;                       // empty / axis-stop events never change the volume
                wheelAcc += dy;
                const steps = Math.trunc(wheelAcc / 120);   // one mouse-wheel notch = 120
                if (steps === 0)
                    return;
                wheelAcc -= steps * 120;
                root.audioItem.setVolume(root.volumePercent + steps * root.cfg.volumeStep);
            }

            Kirigami.Icon {
                anchors.fill: parent
                source: root.cfg.compactIcon || "view-grid"
                active: compact.containsMouse
            }

            // privacy dot: some app is recording
            Rectangle {
                visible: root.cfg.compactMicDot && root.micInUse && !root.micMuted
                width: Math.max(6, compact.width * 0.28)
                height: width
                radius: width / 2
                anchors.right: parent.right
                anchors.top: parent.top
                color: Kirigami.Theme.neutralTextColor
                border.width: 1
                border.color: Kirigami.Theme.backgroundColor
            }
            // muted badge
            Rectangle {
                visible: root.cfg.compactMutedBadge && root.audioAvailable && root.volumeMuted
                width: Math.max(6, compact.width * 0.28)
                height: width
                radius: width / 2
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                color: Kirigami.Theme.negativeTextColor
                border.width: 1
                border.color: Kirigami.Theme.backgroundColor
            }
        }
    }

    // ---- Full representation --------------------------------------------------------------------
    fullRepresentation: Component {
        Item {
            id: panel

            // Height follows the content, but never beyond the screen. When the
            // content is taller, the middle part scrolls and the bottom bar stays.
            readonly property int panelWidth: root.cfg.panelWidth
            readonly property int bottomHeight: root.cfg.bottomOrder.length > 0 ? 52 + 16 : 0
            readonly property int wantedHeight: scroller.contentHeight + bottomHeight + 48 + 2
            readonly property int panelHeight: Math.min(Math.max(560, wantedHeight),
                                                        Screen.height > 0 ? Screen.height * 0.92 : 1000)

            implicitWidth: panelWidth
            implicitHeight: panelHeight
            Layout.minimumWidth: panelWidth
            Layout.minimumHeight: panelHeight
            Layout.preferredWidth: panelWidth
            Layout.preferredHeight: panelHeight

            // ---------------------------------------------------------------- colours
            // Everything inside uses Kirigami.Theme, so overriding it here recolours
            // the whole popup. Roles used by this widget:
            //   textColor              icons + text
            //   highlightedTextColor   icons + text on an active tile / on slider progress
            //   highlightColor         active tile + slider progress
            //   alternateBackgroundColor  inactive tile / pill / card
            //   activeBackgroundColor     slider track
            //   backgroundColor        popup background
            Item {
                id: sysTheme          // untouched system colours, for the "theme" mode
                visible: false
                Kirigami.Theme.colorSet: Kirigami.Theme.Window
                Kirigami.Theme.inherit: false
            }
            readonly property bool custom: root.cfg.useCustomColors

            Kirigami.Theme.colorSet: Kirigami.Theme.Window
            Kirigami.Theme.inherit: false
            Kirigami.Theme.backgroundColor: custom ? root.cfg.colorBackground : sysTheme.Kirigami.Theme.backgroundColor
            Kirigami.Theme.textColor: custom ? root.cfg.colorText : sysTheme.Kirigami.Theme.textColor
            Kirigami.Theme.highlightColor: custom ? root.cfg.colorAccent : sysTheme.Kirigami.Theme.highlightColor
            Kirigami.Theme.highlightedTextColor: custom ? root.cfg.colorActiveText : sysTheme.Kirigami.Theme.highlightedTextColor
            Kirigami.Theme.alternateBackgroundColor: custom
                ? root.cfg.colorTile
                : Kirigami.ColorUtils.tintWithAlpha(sysTheme.Kirigami.Theme.backgroundColor, sysTheme.Kirigami.Theme.textColor, 0.14)
            Kirigami.Theme.activeBackgroundColor: custom
                ? root.cfg.colorTrack
                : Kirigami.ColorUtils.tintWithAlpha(sysTheme.Kirigami.Theme.backgroundColor, sysTheme.Kirigami.Theme.textColor, 0.16)

            focus: true
            Keys.onEscapePressed: event => {
                if (root.showAnyPanel) {
                    root.closePanel();
                    event.accepted = true;
                }
            }

            Rectangle {
                id: bgRect
                anchors.fill: parent
                anchors.margins: 1
                radius: root.cfg.cornerRadius
                color: Qt.rgba(Kirigami.Theme.backgroundColor.r,
                               Kirigami.Theme.backgroundColor.g,
                               Kirigami.Theme.backgroundColor.b, root.cfg.backgroundOpacity / 100)

                // (no layer / mask here: the rounded Rectangle already clips its own
                //  corners and everything inside is inset, so this saves a full-popup
                //  GPU render pass on every repaint)

                // ================= Page 1: main page =================
                ColumnLayout {
                    id: mainPage
                    anchors.fill: parent
                    anchors.margins: 24
                    spacing: 16

                    opacity: root.showAnyPanel ? 0 : 1
                    scale: root.showAnyPanel ? 0.96 : 1
                    transform: Translate {
                        x: root.showAnyPanel ? -40 : 0
                        Behavior on x { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }
                    }
                    visible: opacity > 0
                    enabled: !root.showAnyPanel
                    Behavior on opacity { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }
                    Behavior on scale { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }

                    // Scrollable part: sections in the order chosen in Settings -> Layout.
                    Flickable {
                        id: scroller
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        Layout.preferredHeight: contentHeight
                        clip: true
                        contentWidth: width
                        contentHeight: sectionsColumn.implicitHeight
                        boundsBehavior: Flickable.StopAtBounds
                        interactive: contentHeight > height

                        ColumnLayout {
                            id: sectionsColumn
                            width: scroller.width
                            spacing: 16

                            Repeater {
                                model: root.cfg.sectionOrder

                                delegate: Loader {
                                    id: section
                                    required property string modelData
                                    Layout.fillWidth: true
                                    visible: item ? item.shouldShow !== false : false
                                    sourceComponent: {
                                        switch (modelData) {
                                        case "header":  return headerC;
                                        case "notifications": return notificationsC;
                                        case "sliders": return slidersC;
                                        case "tiles":   return tilesC;
                                        case "media":   return mediaC;
                                        }
                                        return null;     // unknown / old ids (e.g. "bottom") are ignored
                                    }
                                    onLoaded: item.width = Qt.binding(() => section.width)
                                }
                            }
                        }
                    }

                    // Navigation bar: always pinned to the bottom, never scrolls away.
                    Loader {
                        id: bottomBar
                        Layout.fillWidth: true
                        Layout.preferredHeight: 52
                        visible: root.cfg.bottomOrder.length > 0
                        sourceComponent: bottomC
                        onLoaded: item.width = Qt.binding(() => bottomBar.width)
                    }
                }

                // ================= Sub-panels =================
                PanelSlot {
                    shown: root.currentPanel === "wifi"
                    WifiPanel {
                        anchors.fill: parent
                        handler: nmHandler
                        enabledConnections: root.nmEnabled
                        onBack: root.closePanel()
                        onOpenSettings: root.runSystem(() => root.system.openKcm("kcm_networkmanagement"), true)
                    }
                }
                PanelSlot {
                    shown: root.currentPanel === "bluetooth"
                    BluetoothPanel {
                        anchors.fill: parent
                        bluetoothOn: root.bluetoothOn
                        onBack: root.closePanel()
                        onToggleBluetooth: root.toggleBluetooth()
                        onOpenSettings: root.runSystem(() => root.system.openKcm("kcm_bluetooth"), true)
                    }
                }
                PanelSlot {
                    shown: root.currentPanel === "sound" || root.currentPanel === "volume" || root.currentPanel === "mic"
                    AudioPanel {
                        anchors.fill: parent
                        audio: root.audioItem
                        mode: root.currentPanel === "volume" ? "output" : (root.currentPanel === "mic" ? "input" : "all")
                        wheelStep: root.cfg.volumeStep
                        onBack: root.closePanel()
                        onOpenSettings: root.runSystem(() => root.system.openKcm("kcm_pulseaudio"), true)
                    }
                }
                PanelSlot {
                    shown: root.currentPanel === "brightness"
                    BrightnessPanel {
                        anchors.fill: parent
                        system: root.system
                        minPercent: root.cfg.brightnessMinPercent
                        stepPercent: root.cfg.brightnessStep
                        onBack: root.closePanel()
                        onOpenSettings: root.runSystem(() => root.system.openKcm("kcm_kscreen"), true)
                    }
                }
                PanelSlot {
                    shown: root.currentPanel === "controls"
                    ControlsPanel {
                        anchors.fill: parent
                        sliderIds: root.cfg.controlsSliders
                        audio: root.audioItem
                        kde: root.kde
                        volumeStep: root.cfg.volumeStep
                        brightnessMin: root.cfg.brightnessMinPercent
                        brightnessStep: root.cfg.brightnessStep
                        onBack: root.closePanel()
                    }
                }
                PanelSlot {
                    shown: root.currentPanel === "kdeconnect"
                    KdeConnectPanel {
                        anchors.fill: parent
                        kde: root.kde
                        sectionIds: root.cfg.kdeconnectSections
                        volumeStep: root.cfg.volumeStep
                        onBack: root.closePanel()
                    }
                }
                PanelSlot {
                    shown: root.currentPanel === "tray"
                    AppletsPanel {
                        anchors.fill: parent
                        onBack: root.closePanel()
                        onActivated: root.collapseIfWanted()
                    }
                }
                PanelSlot {
                    shown: root.currentPanel === "power"
                    PowerMenuPanel {
                        anchors.fill: parent
                        system: root.system
                        onBack: root.closePanel()
                        onDone: root.collapseIfWanted()
                    }
                }
            }

            // ---------------------------------------------------------------- sections
            Component {
                id: headerC
                HeaderClock {
                    wifiOn: root.wifiOn
                    bluetoothOn: root.bluetoothOn
                    batteryPresent: root.batteryPresent
                    batteryPercent: root.batteryPercent
                    batteryCharging: root.batteryCharging
                    volumeMuted: root.volumeMuted
                    volumePercent: root.volumePercent
                    audioAvailable: root.audioAvailable
                    micMuted: root.micMuted
                    micInUse: root.micInUse
                    dndOn: root.dndOn
                    caffeineOn: root.caffeineOn
                    phoneReachable: root.kde.reachable
                    phoneBattery: root.kde.battery
                    phoneCharging: root.kde.charging

                    iconOrder: root.cfg.headerIcons
                    showSeconds: root.cfg.showSeconds
                    clockFormat: root.cfg.clockFormat
                    showDate: root.cfg.showDate
                    dateFormat: root.cfg.dateFormat
                    clockSize: root.cfg.clockSize
                    showBatteryPercent: root.cfg.showBatteryPercent
                    batteryLow: root.cfg.batteryLowThreshold

                    clockFont: root.cfg.clockFont
                    clockWeightIndex: root.cfg.clockWeight
                    clockItalic: root.cfg.clockItalic
                    clockSpacing: root.cfg.clockSpacing
                    clockColorMode: root.cfg.clockColorMode
                    clockCustomColor: root.cfg.clockColor
                    clockOpacity: root.cfg.clockOpacity
                    dateFont: root.cfg.dateFont
                    dateSize: root.cfg.dateSize
                    dateWeightIndex: root.cfg.dateWeight
                    dateItalic: root.cfg.dateItalic
                    dateSpacing: root.cfg.dateSpacing
                    dateUppercase: root.cfg.dateUppercase
                    dateColorMode: root.cfg.dateColorMode
                    dateCustomColor: root.cfg.dateColor
                    dateOpacity: root.cfg.dateOpacity
                    dateGap: root.cfg.dateGap

                    onVolumeClicked: root.audioItem.toggleMute()
                    onMicClicked: root.audioItem.toggleMicMute()
                }
            }

            Component {
                id: slidersC
                ColumnLayout {
                    spacing: 16
                    readonly property bool shouldShow: root.cfg.sliderOrder.length > 0

                    Repeater {
                        model: root.cfg.sliderOrder
                        delegate: Loader {
                            id: sl
                            required property string modelData
                            Layout.fillWidth: true
                            Layout.preferredHeight: 56
                            visible: {
                                if (modelData === "brightness") return true;
                                if (modelData === "phonevolume") return root.kde.reachable;
                                return root.audioAvailable;
                            }
                            sourceComponent: {
                                switch (modelData) {
                                case "brightness":  return brightnessC;
                                case "volume":      return volumeC;
                                case "mic":         return micC;
                                case "phonevolume": return phoneC;
                                }
                                return null;
                            }
                            onLoaded: {
                                item.width = Qt.binding(() => sl.width);
                                item.height = Qt.binding(() => sl.height);
                            }
                        }
                    }
                }
            }

            Component {
                id: brightnessC
                BrightnessSlider {
                    minPercent: root.cfg.brightnessMinPercent
                    stepPercent: root.cfg.brightnessStep
                    showPercent: root.cfg.showSliderPercent
                }
            }
            Component {
                id: volumeC
                VolumeSlider {
                    audio: root.audioItem
                    step: root.cfg.volumeStep
                    showPercent: root.cfg.showSliderPercent
                    showChevron: true
                    onChevronClicked: root.openPanel("sound")
                }
            }
            Component {
                id: micC
                MicSlider {
                    audio: root.audioItem
                    step: root.cfg.volumeStep
                    showPercent: root.cfg.showSliderPercent
                    showChevron: true
                    onChevronClicked: root.openPanel("sound")
                }
            }
            Component {
                id: phoneC
                PhoneVolumeSlider {
                    kde: root.kde
                    step: root.cfg.volumeStep
                    showPercent: root.cfg.showSliderPercent
                    showChevron: true
                    onChevronClicked: root.openPanel("kdeconnect")
                }
            }

            Component {
                id: tilesC
                TileGrid {
                    readonly property bool shouldShow: root.cfg.tileOrder.length > 0
                    ctrl: root
                    registry: reg
                    order: root.cfg.tileOrder
                    wideIds: root.cfg.wideTiles
                    round17Ids: root.cfg.round17Tiles
                    wide17Ids: root.cfg.wide17Tiles
                    wide17sIds: root.cfg.wide17sTiles
                    hideUnavailable: root.cfg.hideUnavailableTiles
                    showLabels: root.cfg.showTileLabels
                    tileSize: root.cfg.tileSize
                }
            }

            // Isolated in a Loader: if the notification module is missing, only this section is absent.
            Component {
                id: notificationsC
                Item {
                    id: nw
                    readonly property bool shouldShow: nLoader.item ? nLoader.item.shouldShow : false
                    implicitHeight: nLoader.item ? nLoader.item.implicitHeight : 0
                    Loader {
                        id: nLoader
                        anchors.left: parent.left
                        anchors.right: parent.right
                        source: "components/NotificationsCard.qml"
                        onLoaded: item.width = Qt.binding(() => nLoader.width)
                    }
                }
            }

            Component {
                id: mediaC
                MediaPlayerCard {
                    readonly property bool shouldShow: visibilityConfig === 0 || (visibilityConfig === 1 && hasActiveMedia)
                }
            }

            Component {
                id: bottomC
                RowLayout {
                    id: bottomRow
                    spacing: 12
                    readonly property bool hasTray: root.cfg.bottomOrder.indexOf("tray") >= 0

                    Item { Layout.fillWidth: true; visible: !bottomRow.hasTray }

                    Repeater {
                        model: root.cfg.bottomOrder
                        delegate: Loader {
                            id: bl
                            required property string modelData
                            Layout.fillWidth: modelData === "tray"
                            Layout.preferredHeight: 52
                            Layout.preferredWidth: modelData === "tray" ? 1 : 52
                            sourceComponent: {
                                switch (modelData) {
                                case "tray":     return trayC;
                                case "settings": return settingsC;
                                case "power":    return powerC;
                                }
                                return null;
                            }
                            onLoaded: {
                                item.width = Qt.binding(() => bl.width);
                                item.height = Qt.binding(() => bl.height);
                            }
                        }
                    }
                }
            }

            Component {
                id: trayC
                Rectangle {
                    radius: height / 2
                    color: Kirigami.Theme.alternateBackgroundColor
                    opacity: trayArea.pressed ? 0.8 : 1
                    scale: trayArea.pressed ? 0.96 : 1
                    Behavior on scale { NumberAnimation { duration: 120 } }

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 20
                        anchors.rightMargin: 16
                        spacing: 12

                        PixelIcon {
                            source: Qt.resolvedUrl("icons/apps.svg")
                            size: 20
                            color: Kirigami.Theme.textColor
                        }
                        PixelLabel {
                            Layout.fillWidth: true
                            text: i18n("System Tray")
                            font.weight: Font.Medium
                            elide: Text.ElideRight
                        }
                        PixelIcon {
                            source: Qt.resolvedUrl("icons/chevron-right.svg")
                            size: 16
                            color: Kirigami.Theme.textColor
                            opacity: 0.6
                        }
                    }
                    MouseArea {
                        id: trayArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.openPanel("tray")
                    }
                }
            }
            Component {
                id: settingsC
                CircleButton {
                    size: 52
                    iconName: Qt.resolvedUrl("icons/settings.svg")
                    toolTip: i18n("Settings")
                    onClicked: root.runSystem(() => root.system.launch(root.cfg.settingsCommand), true)
                }
            }
            Component {
                id: powerC
                CircleButton {
                    size: 52
                    iconName: Qt.resolvedUrl("icons/power.svg")
                    toolTip: i18n("Power")
                    color: Kirigami.Theme.highlightColor
                    iconColor: Kirigami.Theme.highlightedTextColor
                    onClicked: {
                        if (root.cfg.powerAction === 1)
                            root.runSystem(() => root.system.promptAll(), true);
                        else
                            root.openPanel("power");
                    }
                }
            }
        }
    }
}
