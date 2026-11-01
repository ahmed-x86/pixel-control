import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.bluezqt as BluezQt

// Paired Bluetooth devices: tap to connect / disconnect. Shows battery level
// when the device reports it.
Item {
    id: root

    property bool bluetoothOn: false
    signal back()
    signal toggleBluetooth()
    signal openSettings()

    readonly property var devices: BluezQt.Manager.devices

    function pairedDevices() {
        const out = [];
        const all = devices || [];
        for (let i = 0; i < all.length; ++i)
            if (all[i].paired)
                out.push(all[i]);
        // connected first
        out.sort((a, b) => (b.connected ? 1 : 0) - (a.connected ? 1 : 0));
        return out;
    }

    function toggleDevice(dev) {
        if (dev.connected) {
            if (typeof dev.disconnectFromDevice === "function") dev.disconnectFromDevice();
        } else {
            if (typeof dev.connectToDevice === "function") dev.connectToDevice();
        }
    }

    function batteryOf(dev) {
        return dev.battery && dev.battery.percentage !== undefined ? dev.battery.percentage : -1;
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 16

        PanelHeader {
            title: i18n("Bluetooth")
            onBack: root.back()
        }

        // Main switch
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 72
            radius: 36
            scale: swArea.pressed ? 0.97 : 1.0
            color: root.bluetoothOn
                   ? Kirigami.Theme.highlightColor
                   : Kirigami.Theme.alternateBackgroundColor
            Behavior on color { ColorAnimation { duration: 200 } }
            Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }

            readonly property color fg: root.bluetoothOn ? Kirigami.Theme.highlightedTextColor : Kirigami.Theme.textColor

            MouseArea {
                id: swArea
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: root.toggleBluetooth()
            }
            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 22
                anchors.rightMargin: 18
                spacing: 12
                PixelIcon {
                    source: Qt.resolvedUrl("../icons/bluetooth.svg")
                    size: 24
                    color: parent.parent.fg
                }
                PixelLabel {
                    Layout.fillWidth: true
                    text: root.bluetoothOn ? i18n("Bluetooth is on") : i18n("Bluetooth is off")
                    font.pixelSize: 16
                    font.bold: true
                    color: parent.parent.fg
                }
                QQC2.Switch {
                    checked: root.bluetoothOn
                    onToggled: {
                        root.toggleBluetooth();
                        checked = Qt.binding(() => root.bluetoothOn);
                    }
                }
            }
        }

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
                boundsBehavior: Flickable.StopAtBounds
                // Re-evaluated whenever the device list changes.
                model: root.bluetoothOn ? root.pairedDevices() : []

                delegate: ListRow {
                    required property var modelData
                    width: ListView.view.width
                    readonly property int battery: root.batteryOf(modelData)
                    iconSource: Qt.resolvedUrl("../icons/bluetooth-device.svg")
                    title: modelData.name
                    subtitle: modelData.connected
                              ? (battery >= 0 ? i18n("Connected · %1%", battery) : i18n("Connected"))
                              : i18n("Tap to connect")
                    highlighted: modelData.connected
                    showCheck: modelData.connected
                    onClicked: root.toggleDevice(modelData)
                }

                PixelLabel {
                    anchors.centerIn: parent
                    visible: list.count === 0
                    horizontalAlignment: Text.AlignHCenter
                    width: parent.width - 32
                    wrapMode: Text.WordWrap
                    text: root.bluetoothOn ? i18n("No paired devices") : i18n("Bluetooth is off")
                    font.pixelSize: 15
                    font.weight: Font.Medium
                    color: Kirigami.Theme.textColor
                    opacity: 0.6
                }
            }
        }

        PillButton {
            Layout.fillWidth: true
            Layout.preferredHeight: 56
            title: i18n("Pair new device")
            iconName: Qt.resolvedUrl("../icons/add.svg")
            onClicked: root.openSettings()
        }
    }
}
