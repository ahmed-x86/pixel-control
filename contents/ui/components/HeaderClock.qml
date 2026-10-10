import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

Item {
    id: root

    property bool wifiOn: false
    property bool bluetoothOn: false

    property bool batteryPresent: false
    property int batteryPercent: 0
    property bool batteryCharging: false

    property date now: new Date()

    // Breeze ships battery-000 ... battery-100 (+ "-charging") in steps of 10.
    readonly property string batteryIcon: {
        const step = Math.max(0, Math.min(100, Math.round(batteryPercent / 10) * 10));
        return "battery-" + String(step).padStart(3, "0") + (batteryCharging ? "-charging" : "");
    }

    implicitHeight: clockColumn.implicitHeight

    Timer {
        interval: 1000
        repeat: true
        running: root.visible
        triggeredOnStart: true
        onTriggered: root.now = new Date()
    }

    RowLayout {
        anchors.fill: parent
        spacing: 12

        ColumnLayout {
            id: clockColumn
            Layout.alignment: Qt.AlignTop | Qt.AlignLeft
            spacing: 0

            PlasmaComponents.Label {
                text: Qt.formatTime(root.now, Qt.locale().timeFormat(Locale.ShortFormat))
                font.pixelSize: 52
                font.weight: Font.Light
                color: Kirigami.Theme.textColor
            }
            PlasmaComponents.Label {
                text: Qt.formatDate(root.now, "dddd, d MMMM")
                font.pixelSize: 16
                color: Kirigami.Theme.textColor
                opacity: 0.7
            }
        }

        Item { Layout.fillWidth: true }

        RowLayout {
            Layout.alignment: Qt.AlignTop | Qt.AlignRight
            Layout.topMargin: 12
            spacing: 8

            PixelIcon {
                source: "network-wireless-symbolic"
                size: 20
                color: Kirigami.Theme.textColor
                visible: root.wifiOn
            }
            PixelIcon {
                source: "network-bluetooth-symbolic"
                size: 20
                color: Kirigami.Theme.textColor
                visible: root.bluetoothOn
            }

            // Battery: icon (with charging bolt variant) + percentage.
            RowLayout {
                spacing: 4
                visible: root.batteryPresent

                Accessible.name: i18n("Battery %1%", root.batteryPercent)
                    + (root.batteryCharging ? ", " + i18n("charging") : "")

                PixelIcon {
                    source: root.batteryIcon
                    size: 22
                    color: Kirigami.Theme.textColor
                }
                PlasmaComponents.Label {
                    text: i18n("%1%", root.batteryPercent)
                    font.pixelSize: 14
                    font.weight: Font.Medium
                    color: Kirigami.Theme.textColor
                }
            }
        }
    }
}
