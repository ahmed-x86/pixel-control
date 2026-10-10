import QtQuick
import QtQuick.Layouts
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

    readonly property bool inPanel: Plasmoid.formFactor === PlasmaCore.Types.Horizontal
                                    || Plasmoid.formFactor === PlasmaCore.Types.Vertical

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

    // Which page is showing: false = quick settings grid, true = Wi-Fi sub-panel.
    property bool showWifiPanel: false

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

    readonly property var quickTiles: [
        { icon: "notifications-disabled-symbolic", label: i18n("Do Not Disturb") },
        { icon: "redshift-status-on",              label: i18n("Night Light") },
        { icon: "network-flightmode-on",           label: i18n("Airplane mode") },
        { icon: "object-rotate-right",             label: i18n("Auto-rotate") },
        { icon: "media-record",                    label: i18n("Screen record") },
        { icon: "document-edit",                   label: i18n("Edit tiles") }
    ]

    // Reset to the grid whenever the popup closes.
    onExpandedChanged: if (!expanded) showWifiPanel = false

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
                anchors.fill: parent
                radius: 32
                color: root.inPanel ? "transparent"
                                    : Qt.rgba(Kirigami.Theme.backgroundColor.r,
                                              Kirigami.Theme.backgroundColor.g,
                                              Kirigami.Theme.backgroundColor.b, 0.92)
                border.width: root.inPanel ? 0 : 1
                border.color: Qt.rgba(Kirigami.Theme.textColor.r,
                                      Kirigami.Theme.textColor.g,
                                      Kirigami.Theme.textColor.b, 0.12)

                // ================= Page 1: quick settings =================
                ColumnLayout {
                    id: mainPage
                    anchors.fill: parent
                    anchors.margins: 24
                    spacing: 16

                    opacity: root.showWifiPanel ? 0 : 1
                    scale: root.showWifiPanel ? 0.96 : 1
                    transform: Translate { x: root.showWifiPanel ? -40 : 0
                        Behavior on x { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } } }
                    visible: opacity > 0
                    enabled: !root.showWifiPanel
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
                            iconName: "network-wireless-symbolic"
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
                            iconName: "network-bluetooth-symbolic"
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

                        Repeater {
                            model: root.quickTiles.slice(0, 4)
                            GridButton {
                                required property var modelData
                                iconName: modelData.icon
                                label: modelData.label
                                onClicked: isActive = !isActive
                            }
                        }

                        PillButton {
                            Layout.columnSpan: 2
                            Layout.fillWidth: true
                            Layout.preferredHeight: 72
                            title: i18n("Power Mode")
                            subtitle: root.profileAvailable ? power.item.profileLabel : i18n("Unavailable")
                            iconName: power.item ? power.item.profileIcon : "battery-profile-powersave"
                            isActive: root.profileAvailable && root.profile !== "balanced"
                            enabled: root.profileAvailable && !root.profileBusy
                            onClicked: power.item.cycleProfile()
                        }

                        Repeater {
                            model: root.quickTiles.slice(4)
                            GridButton {
                                required property var modelData
                                iconName: modelData.icon
                                label: modelData.label
                                onClicked: isActive = !isActive
                            }
                        }
                    }

                    Item { Layout.fillHeight: true }

                    MediaPlayerCard {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 148
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 52
                        spacing: 12

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 52
                            radius: 26
                            color: Kirigami.ColorUtils.tintWithAlpha(Kirigami.Theme.backgroundColor,
                                                                     Kirigami.Theme.textColor, 0.14)

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 20
                                anchors.rightMargin: 20
                                spacing: 12

                                PixelIcon {
                                    source: "help-about-symbolic"
                                    size: 20
                                    color: Kirigami.Theme.textColor
                                }
                                PixelLabel {
                                    Layout.fillWidth: true
                                    text: i18n("Pixel Control")
                                    font.weight: Font.Medium
                                    elide: Text.ElideRight
                                }
                            }
                        }

                        CircleButton {
                            size: 52
                            iconName: "settings-configure"
                            toolTip: i18n("Settings")
                            // TODO: open System Settings
                        }

                        CircleButton {
                            size: 52
                            iconName: "system-shutdown"
                            toolTip: i18n("Power")
                            color: Kirigami.Theme.highlightColor
                            iconColor: Kirigami.Theme.highlightedTextColor
                            // TODO: session management / shutdown dialog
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
            }
        }
    }
}
