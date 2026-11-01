import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.plasma.networkmanagement as PlasmaNM

// Wi-Fi only sub-panel (no mobile data). LTR: icon left, text right.
Item {
    id: root

    // Passed in from main.qml so the switch and the Internet pill share one source of truth.
    required property var handler
    required property var enabledConnections

    readonly property bool wifiOn: enabledConnections.wirelessEnabled

    signal back()
    signal openSettings()

    // Re-scan whenever the panel becomes visible.
    onVisibleChanged: if (visible && wifiOn) handler.requestScan()

    PlasmaNM.NetworkModel { id: connectionModel }
    PlasmaNM.AppletProxyModel {
        id: networkProxy
        sourceModel: connectionModel
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 16

        // ---- Title row ----------------------------------------------------
        PanelHeader {
            title: i18n("Internet")
            actionIcon: Qt.resolvedUrl("../icons/refresh.svg")
            actionToolTip: i18n("Scan for networks")
            onBack: root.back()
            onAction: if (root.wifiOn) root.handler.requestScan()
        }

        // ---- Wi-Fi main switch -------------------------------------------
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 72
            radius: 36
            scale: switchArea.pressed ? 0.97 : 1.0
            color: root.wifiOn
                   ? Kirigami.Theme.highlightColor
                   : Kirigami.Theme.alternateBackgroundColor
            Behavior on color { ColorAnimation { duration: 200 } }
            Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }

            readonly property color fg: root.wifiOn ? Kirigami.Theme.highlightedTextColor : Kirigami.Theme.textColor

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 22
                anchors.rightMargin: 18
                spacing: 12

                PixelIcon {
                    source: Qt.resolvedUrl("../icons/wifi.svg")
                    size: 24
                    color: parent.parent.fg
                }
                PixelLabel {
                    Layout.fillWidth: true
                    text: i18n("Wi-Fi")
                    font.pixelSize: 16
                    font.bold: true
                    color: parent.parent.fg
                }
                QQC2.Switch {
                    id: wifiSwitch
                    checked: root.wifiOn
                    // Keep the binding alive after the user flips it.
                    onToggled: {
                        root.handler.enableWireless(checked);
                        checked = Qt.binding(() => root.wifiOn);
                    }
                }
            }

            MouseArea {
                id: switchArea
                anchors.fill: parent
                anchors.rightMargin: 80   // the Switch handles its own clicks
                cursorShape: Qt.PointingHandCursor
                onClicked: root.handler.enableWireless(!root.wifiOn)
            }
        }

        // ---- Network list --------------------------------------------------
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            radius: 32
            color: Kirigami.ColorUtils.tintWithAlpha(Kirigami.Theme.backgroundColor, Kirigami.Theme.textColor, 0.08)
            clip: true

            ListView {
                id: list
                anchors.fill: parent
                anchors.margins: 8
                spacing: 4
                clip: true
                model: root.wifiOn ? networkProxy : null
                boundsBehavior: Flickable.StopAtBounds

                delegate: Item {
                    id: row

                    // Only wireless networks that are in range carry an access point path.
                    readonly property bool isWifi: !!model.SpecificPath
                    readonly property bool connected: model.ConnectionState === PlasmaNM.Enums.Activated
                    readonly property bool connecting: model.ConnectionState === PlasmaNM.Enums.Activating
                    readonly property int signal: model.Signal !== undefined ? model.Signal : 0
                    readonly property string signalIcon: Qt.resolvedUrl("../icons/wifi.svg")

                    width: ListView.view.width
                    height: isWifi ? 64 : 0
                    visible: isWifi

                    Rectangle {
                        anchors.fill: parent
                        radius: 24
                        scale: rowArea.pressed ? 0.97 : 1.0
                        color: row.connected
                               ? Kirigami.ColorUtils.tintWithAlpha(Kirigami.Theme.backgroundColor, Kirigami.Theme.highlightColor, 0.3)
                               : (rowArea.containsMouse
                                  ? Kirigami.ColorUtils.tintWithAlpha(Kirigami.Theme.backgroundColor, Kirigami.Theme.textColor, 0.10)
                                  : "transparent")
                        Behavior on color { ColorAnimation { duration: 200 } }
                        Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 16
                            anchors.rightMargin: 16
                            spacing: 14

                            PixelIcon {
                                source: row.signalIcon
                                size: 24
                                color: Kirigami.Theme.textColor
                            }
                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 0
                                PixelLabel {
                                    Layout.fillWidth: true
                                    text: model.ItemUniqueName
                                    font.pixelSize: 15
                                    font.bold: row.connected
                                    font.weight: row.connected ? Font.Bold : Font.Medium
                                    color: Kirigami.Theme.textColor
                                    elide: Text.ElideRight
                                }
                                PixelLabel {
                                    Layout.fillWidth: true
                                    visible: row.connected || row.connecting
                                    text: row.connecting ? i18n("Connecting…") : i18n("Connected")
                                    font.pixelSize: 12
                                    font.weight: Font.Medium
                                    color: Kirigami.Theme.textColor
                                    opacity: 0.7
                                }
                            }
                            PixelIcon {
                                visible: row.connected
                                source: Qt.resolvedUrl("../icons/check.svg")
                                size: 20
                                color: Kirigami.Theme.highlightColor
                            }
                        }

                        MouseArea {
                            id: rowArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (row.connected)
                                    root.handler.deactivateConnection(model.ConnectionPath, model.DevicePath);
                                else if (model.ConnectionPath)
                                    root.handler.activateConnection(model.ConnectionPath, model.DevicePath, model.SpecificPath);
                                else
                                    root.handler.addAndActivateConnection(model.DevicePath, model.SpecificPath);
                            }
                        }
                    }
                }

                PixelLabel {
                    anchors.centerIn: parent
                    visible: !root.wifiOn || list.count === 0
                    text: root.wifiOn ? i18n("No networks found") : i18n("Wi-Fi is off")
                    font.pixelSize: 15
                    font.weight: Font.Medium
                    color: Kirigami.Theme.textColor
                    opacity: 0.6
                }
            }
        }

        // ---- Footer ----------------------------------------------------------
        RowLayout {
            Layout.fillWidth: true
            spacing: 12
            PillButton {
                Layout.fillWidth: true
                Layout.preferredWidth: 1
                Layout.preferredHeight: 56
                title: i18n("Network settings")
                iconName: Qt.resolvedUrl("../icons/settings.svg")
                onClicked: root.openSettings()
            }
            PillButton {
                Layout.fillWidth: true
                Layout.preferredWidth: 1
                Layout.preferredHeight: 56
                title: i18n("Done")
                iconName: Qt.resolvedUrl("../icons/check.svg")
                isActive: true
                onClicked: root.back()
            }
        }
    }
}
