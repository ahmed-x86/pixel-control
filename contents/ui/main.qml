import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami
import org.kde.plasma.networkmanagement as PlasmaNM
import org.kde.bluezqt as BluezQt
import "components"

PlasmoidItem {
    id: root

    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    Plasmoid.icon: "view-grid"
    toolTipMainText: i18n("Pixel Control")

    // ---- System services ---------------------------------------------------
    PlasmaNM.NetworkStatus { id: networkStatus }
    PlasmaNM.Handler { id: networkHandler }
    PlasmaNM.EnabledConnections { id: enabledConnections }
    readonly property var nmEnabled: enabledConnections

    Loader {
        id: power
        source: "components/PowerBackend.qml"
    }
    readonly property bool batteryPresent: power.item ? power.item.batteryPresent : false
    readonly property int batteryPercent: power.item ? power.item.batteryPercent : 0
    readonly property bool batteryCharging: power.item ? power.item.batteryCharging : false
    readonly property bool profileAvailable: power.item ? power.item.profileAvailable : false
    readonly property bool profileBusy: power.item ? power.item.profileBusy : false
    readonly property string profile: power.item ? power.item.profile : ""

    readonly property bool wifiOn: enabledConnections.wirelessEnabled
    readonly property bool bluetoothOn: BluezQt.Manager.bluetoothOperational

    // ---- Navigation States ----
    property bool showWifiPanel: false
    property bool showAppletsPanel: false
    // خاصية مساعدة لمعرفة ما إذا كانت أي لوحة فرعية مفتوحة
    readonly property bool showAnyPanel: root.showWifiPanel || root.showAppletsPanel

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

    function toggleBluetooth() {
        const enable = !BluezQt.Manager.bluetoothOperational;
        BluezQt.Manager.bluetoothBlocked = !enable;
        BluezQt.Manager.adapters.forEach(function (adapter) {
            adapter.powered = enable;
        });
    }

    onExpandedChanged: function(expanded) {
        if (!expanded) {
            root.showWifiPanel = false;
            root.showAppletsPanel = false;
        }
    }

    compactRepresentation: Component {
        MouseArea {
            id: compact
            hoverEnabled: true
            acceptedButtons: Qt.LeftButton
            Layout.minimumWidth: Kirigami.Units.iconSizes.small
            Layout.minimumHeight: Kirigami.Units.iconSizes.small

            Accessible.role: Accessible.Button
            Accessible.name: root.toolTipMainText

            onClicked: root.expanded = !root.expanded

            Kirigami.Icon {
                anchors.fill: parent
                source: "view-grid"
                active: compact.containsMouse
            }
        }
    }

    fullRepresentation: Component {
        Item {
            id: panel

            implicitWidth: 420
            implicitHeight: 800
            Layout.minimumWidth: 420
            Layout.minimumHeight: 800
            Layout.preferredWidth: 420
            Layout.preferredHeight: 800

            Kirigami.Theme.colorSet: Kirigami.Theme.Window
            Kirigami.Theme.inherit: false

            Rectangle {
                id: bgRect
                anchors.fill: parent
                anchors.margins: 1 
                radius: 36
                color: Qt.rgba(Kirigami.Theme.backgroundColor.r,
                               Kirigami.Theme.backgroundColor.g,
                               Kirigami.Theme.backgroundColor.b, 0.95)
                
                layer.enabled: true
                layer.effect: MultiEffect {
                    maskEnabled: true
                    maskSource: ShaderEffectSource {
                        sourceItem: Rectangle {
                            width: bgRect.width
                            height: bgRect.height
                            radius: bgRect.radius
                        }
                    }
                }

                // ================= Page 1: quick settings =================
                ColumnLayout {
                    id: mainPage
                    anchors.fill: parent
                    anchors.margins: 24
                    spacing: 16

                    opacity: root.showAnyPanel ? 0 : 1
                    scale: root.showAnyPanel ? 0.96 : 1
                    transform: Translate { x: root.showAnyPanel ? -40 : 0
                        Behavior on x { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } } }
                    visible: opacity > 0
                    enabled: !root.showAnyPanel
                    Behavior on opacity { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }
                    Behavior on scale { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }

                    HeaderClock {
                        Layout.fillWidth: true
                        wifiOn: root.wifiOn
                        bluetoothOn: root.bluetoothOn
                        batteryPresent: root.batteryPresent
                        batteryPercent: root.batteryPercent
                        batteryCharging: root.batteryCharging
                    }

                    BrightnessSlider {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 56
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 16

                        PillButton {
                            Layout.fillWidth: true
                            Layout.preferredWidth: 1
                            Layout.preferredHeight: 72
                            title: i18n("Internet")
                            subtitle: root.wifiSubtitle
                            iconName: Qt.resolvedUrl("icons/wifi.svg")
                            isActive: root.wifiOn
                            showChevron: true
                            onClicked: root.showWifiPanel = true
                        }

                        PillButton {
                            Layout.fillWidth: true
                            Layout.preferredWidth: 1
                            Layout.preferredHeight: 72
                            title: i18n("Bluetooth")
                            subtitle: root.bluetoothSubtitle
                            iconName: Qt.resolvedUrl("icons/bluetooth.svg")
                            isActive: root.bluetoothOn
                            onClicked: root.toggleBluetooth()
                        }
                    }

                    GridLayout {
                        Layout.fillWidth: true
                        columns: 4
                        rowSpacing: 16
                        columnSpacing: 16
                        uniformCellWidths: true

                        GridButton {
                            iconName: Qt.resolvedUrl("icons/dnd.svg")
                            label: i18n("Do Not Disturb")
                            onClicked: isActive = !isActive
                        }
                        
                        GridButton {
                            iconName: Qt.resolvedUrl("icons/nightlight.svg")
                            label: i18n("Night Light")
                            onClicked: isActive = !isActive
                        }
                        
                        AirplaneModeButton {}
                        
                        GridButton {
                            iconName: Qt.resolvedUrl("icons/autorotate.svg")
                            label: i18n("Auto-rotate")
                            onClicked: isActive = !isActive
                        }

                        PillButton {
                            Layout.columnSpan: 2
                            Layout.fillWidth: true
                            Layout.preferredHeight: 72
                            title: i18n("Power Mode")
                            subtitle: root.profileAvailable ? power.item.profileLabel : i18n("Unavailable")
                            iconName: Qt.resolvedUrl("icons/powermode.svg")
                            isActive: root.profileAvailable && root.profile !== "balanced"
                            enabled: root.profileAvailable && !root.profileBusy
                            onClicked: power.item.cycleProfile()
                        }

                        GridButton {
                            iconName: Qt.resolvedUrl("icons/record.svg")
                            label: i18n("Screen record")
                            onClicked: isActive = !isActive
                        }
                        
                        GridButton {
                            iconName: Qt.resolvedUrl("icons/edit.svg")
                            label: i18n("Edit tiles")
                            onClicked: isActive = !isActive
                        }
                    }

                    Item { Layout.fillHeight: true }

                    MediaPlayerCard {
                        Layout.fillWidth: true
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 52
                        spacing: 12

                        Rectangle {
                            id: trayPill
                            Layout.fillWidth: true
                            Layout.preferredHeight: 52
                            radius: 26
                            color: Kirigami.ColorUtils.tintWithAlpha(Kirigami.Theme.backgroundColor,
                                                                     Kirigami.Theme.textColor, 0.14)
                            
                            opacity: trayPillArea.pressed ? 0.8 : 1
                            scale: trayPillArea.pressed ? 0.96 : 1
                            Behavior on scale { NumberAnimation { duration: 120 } }

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 20
                                anchors.rightMargin: 16
                                spacing: 12

                                PixelIcon {
                                    source: Qt.resolvedUrl("icons/info.svg")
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
                                id: trayPillArea
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.showAppletsPanel = true
                            }
                        }

                        CircleButton {
                            size: 52
                            iconName: Qt.resolvedUrl("icons/settings.svg")
                            toolTip: i18n("Settings")
                        }

                        CircleButton {
                            size: 52
                            iconName: Qt.resolvedUrl("icons/power.svg")
                            toolTip: i18n("Power")
                            color: Kirigami.Theme.highlightColor
                            iconColor: Kirigami.Theme.highlightedTextColor
                        }
                    }
                }

                // ================= Page 2: Wi-Fi sub-panel =================
                WifiPanel {
                    id: wifiPage
                    anchors.fill: parent
                    anchors.margins: 24

                    handler: networkHandler
                    enabledConnections: root.nmEnabled

                    opacity: root.showWifiPanel ? 1 : 0
                    scale: root.showWifiPanel ? 1 : 0.96
                    transform: Translate { x: root.showWifiPanel ? 0 : 40
                        Behavior on x { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } } }
                    visible: opacity > 0
                    enabled: root.showWifiPanel
                    Behavior on opacity { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }
                    Behavior on scale { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }

                    onBack: root.showWifiPanel = false
                }

                // ================= Page 3: Applets sub-panel =================
                AppletsPanel {
                    id: appletsPage
                    anchors.fill: parent
                    anchors.margins: 24

                    opacity: root.showAppletsPanel ? 1 : 0
                    scale: root.showAppletsPanel ? 1 : 0.96
                    transform: Translate { x: root.showAppletsPanel ? 0 : 40
                        Behavior on x { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } } }
                    visible: opacity > 0
                    enabled: root.showAppletsPanel
                    Behavior on opacity { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }
                    Behavior on scale { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }

                    onBack: root.showAppletsPanel = false
                }
            }
        }
    }
}