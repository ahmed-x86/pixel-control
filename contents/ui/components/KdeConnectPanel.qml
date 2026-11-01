import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

// Your phone, through KDE Connect: battery & network, media volume, media
// control and quick actions. Which blocks appear (and in which order) is set in
// Settings -> KDE Connect.
Item {
    id: root

    property var kde: null              // KdeConnectBackend
    property var sectionIds: ["battery", "volume", "media", "actions"]
    property int volumeStep: 5
    signal back()

    readonly property bool ready: kde && kde.cliAvailable && kde.reachable

    ColumnLayout {
        anchors.fill: parent
        spacing: 12

        PanelHeader {
            title: root.kde && root.kde.deviceName.length > 0 ? root.kde.deviceName : i18n("KDE Connect")
            actionIcon: Qt.resolvedUrl("../icons/refresh.svg")
            actionToolTip: i18n("Refresh")
            onBack: root.back()
            onAction: if (root.kde) root.kde.refresh()
        }

        // ---- device chooser (only when several phones are reachable) ----
        Flow {
            Layout.fillWidth: true
            spacing: 8
            visible: root.kde && root.kde.devices.length > 1
            Repeater {
                model: root.kde ? root.kde.devices : []
                delegate: Rectangle {
                    required property var modelData
                    readonly property bool selected: root.kde && modelData.id === root.kde.deviceId
                    opacity: modelData.reachable ? 1 : 0.5
                    height: 36
                    width: chipText.implicitWidth + 28
                    radius: 18
                    color: selected ? Kirigami.Theme.highlightColor : Kirigami.Theme.alternateBackgroundColor
                    PixelLabel {
                        id: chipText
                        anchors.centerIn: parent
                        text: parent.modelData.name
                        font.pixelSize: 13
                        font.weight: Font.Medium
                        color: parent.selected ? Kirigami.Theme.highlightedTextColor : Kirigami.Theme.textColor
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.kde.selectDevice(parent.modelData.id)
                    }
                }
            }
        }

        // ---- empty states ----
        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            visible: !root.ready
            spacing: 12

            Item { Layout.fillHeight: true }
            PixelLabel {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                font.pixelSize: 15
                opacity: 0.7
                text: !root.kde || !root.kde.cliAvailable
                      ? i18n("KDE Connect is not installed (kdeconnect-cli not found).")
                      : i18n("Not connected to any device right now.")
            }
            Item { Layout.fillHeight: true }
        }

        // ---- content ----
        Flickable {
            id: flick
            Layout.fillWidth: true
            Layout.fillHeight: true
            visible: root.ready
            clip: true
            contentWidth: width
            contentHeight: col.implicitHeight
            boundsBehavior: Flickable.StopAtBounds
            QQC2.ScrollBar.vertical: QQC2.ScrollBar { policy: QQC2.ScrollBar.AsNeeded }

            ColumnLayout {
                id: col
                width: flick.width
                spacing: 14

                Repeater {
                    model: root.sectionIds
                    delegate: Loader {
                        id: block
                        required property string modelData
                        Layout.fillWidth: true
                        sourceComponent: {
                            switch (modelData) {
                            case "battery": return batteryC;
                            case "volume":  return volumeC;
                            case "media":   return mediaC;
                            case "actions": return actionsC;
                            }
                            return null;
                        }
                        onLoaded: block.item.width = Qt.binding(() => block.width)
                        visible: item ? item.shouldShow !== false : false
                    }
                }
            }
        }

        PillButton {
            Layout.fillWidth: true
            Layout.preferredHeight: 52
            title: i18n("KDE Connect settings")
            iconName: Qt.resolvedUrl("../icons/settings.svg")
            onClicked: root.kde.openSettings()
        }
    }

    // ------------------------------------------------------------ battery & network
    Component {
        id: batteryC
        Rectangle {
            readonly property bool shouldShow: root.kde && (root.kde.hasBattery || root.kde.networkType.length > 0)
            implicitHeight: 84
            radius: 32
            color: Kirigami.Theme.alternateBackgroundColor

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 22
                anchors.rightMargin: 22
                spacing: 16

                BatteryIcon {
                    visible: root.kde.hasBattery
                    Layout.preferredWidth: 40
                    Layout.preferredHeight: 22
                    percent: root.kde.battery
                    charging: root.kde.charging
                }
                ColumnLayout {
                    spacing: 0
                    PixelLabel {
                        visible: root.kde.hasBattery
                        text: i18n("%1%", root.kde.battery)
                        font.pixelSize: 26
                        font.bold: true
                    }
                    PixelLabel {
                        visible: root.kde.hasBattery
                        text: root.kde.charging ? i18n("Charging") : i18n("On battery")
                        font.pixelSize: 13
                        opacity: 0.7
                    }
                }
                Item { Layout.fillWidth: true }
                ColumnLayout {
                    visible: root.kde.networkType.length > 0
                    spacing: 0
                    Layout.alignment: Qt.AlignRight
                    PixelLabel {
                        Layout.alignment: Qt.AlignRight
                        text: root.kde.networkType
                        font.pixelSize: 18
                        font.bold: true
                    }
                    PixelLabel {
                        Layout.alignment: Qt.AlignRight
                        visible: root.kde.signalStrength >= 0
                        text: i18n("Signal %1/4", root.kde.signalStrength)
                        font.pixelSize: 13
                        opacity: 0.7
                    }
                }
            }
        }
    }

    // ------------------------------------------------------------ volume
    Component {
        id: volumeC
        ColumnLayout {
            readonly property bool shouldShow: true
            spacing: 4
            PixelLabel {
                Layout.leftMargin: 8
                text: i18n("Phone media volume")
                font.pixelSize: 13
                font.bold: true
                opacity: 0.7
            }
            PhoneVolumeSlider {
                Layout.fillWidth: true
                Layout.preferredHeight: 56
                kde: root.kde
                step: root.volumeStep
            }
            PixelLabel {
                visible: !root.kde.hasVolume
                Layout.leftMargin: 8
                Layout.fillWidth: true
                wrapMode: Text.WordWrap
                text: i18n("Start any music or video on the phone, then its volume can be controlled here. (KDE Connect reads the phone volume through a media player; the “Multimedia control” plugin must be enabled.)")
                font.pixelSize: 12
                opacity: 0.6
            }
        }
    }

    // ------------------------------------------------------------ media control
    Component {
        id: mediaC
        Rectangle {
            readonly property bool shouldShow: root.kde && root.kde.hasMedia
            implicitHeight: mediaCol.implicitHeight + 32
            radius: 32
            color: Kirigami.Theme.alternateBackgroundColor

            ColumnLayout {
                id: mediaCol
                anchors.fill: parent
                anchors.margins: 16
                spacing: 8

                PixelLabel {
                    Layout.fillWidth: true
                    text: root.kde.mediaTitle.length > 0 ? root.kde.mediaTitle : i18n("Nothing playing")
                    font.pixelSize: 17
                    font.bold: true
                    elide: Text.ElideRight
                }
                PixelLabel {
                    Layout.fillWidth: true
                    visible: text.length > 0
                    text: root.kde.mediaArtist
                    font.pixelSize: 13
                    opacity: 0.75
                    elide: Text.ElideRight
                }
                RowLayout {
                    Layout.alignment: Qt.AlignHCenter
                    spacing: 16
                    CircleButton {
                        size: 48
                        iconName: Qt.resolvedUrl("../icons/media-skip-backward.svg")
                        toolTip: i18n("Previous")
                        onClicked: root.kde.mediaAction("Previous")
                    }
                    CircleButton {
                        size: 60
                        iconSize: 30
                        color: Kirigami.Theme.highlightColor
                        iconColor: Kirigami.Theme.highlightedTextColor
                        iconName: root.kde.isPlaying ? Qt.resolvedUrl("../icons/media-playback-pause.svg")
                                                     : Qt.resolvedUrl("../icons/media-playback-start.svg")
                        toolTip: root.kde.isPlaying ? i18n("Pause") : i18n("Play")
                        onClicked: root.kde.togglePlay()
                    }
                    CircleButton {
                        size: 48
                        iconName: Qt.resolvedUrl("../icons/media-skip-forward.svg")
                        toolTip: i18n("Next")
                        onClicked: root.kde.mediaAction("Next")
                    }
                }
                // choose which phone app is controlled
                Flow {
                    Layout.fillWidth: true
                    Layout.alignment: Qt.AlignHCenter
                    spacing: 6
                    visible: root.kde.players.length > 1
                    Repeater {
                        model: root.kde.players
                        delegate: Rectangle {
                            required property string modelData
                            readonly property bool selected: modelData === root.kde.player
                            height: 28
                            width: pl.implicitWidth + 20
                            radius: 14
                            color: selected ? Kirigami.Theme.highlightColor : Kirigami.Theme.activeBackgroundColor
                            PixelLabel {
                                id: pl
                                anchors.centerIn: parent
                                text: parent.modelData
                                font.pixelSize: 12
                                color: parent.selected ? Kirigami.Theme.highlightedTextColor : Kirigami.Theme.textColor
                            }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.kde.setPlayer(parent.modelData)
                            }
                        }
                    }
                }
            }
        }
    }

    // ------------------------------------------------------------ actions
    Component {
        id: actionsC
        GridLayout {
            readonly property bool shouldShow: true
            columns: 2
            rowSpacing: 8
            columnSpacing: 8
            uniformCellWidths: true

            component Action: PillButton {
                Layout.fillWidth: true
                Layout.preferredWidth: 1
                Layout.preferredHeight: 56
            }

            Action { title: i18n("Ring phone");     iconName: Qt.resolvedUrl("../icons/phone.svg");  onClicked: root.kde.ring() }
            Action { title: i18n("Ping");           iconName: Qt.resolvedUrl("../icons/refresh.svg");     onClicked: root.kde.ping() }
            Action { title: i18n("Send file");      iconName: Qt.resolvedUrl("../icons/add.svg");         onClicked: root.kde.sendFile() }
            Action { title: i18n("Send clipboard"); iconName: Qt.resolvedUrl("../icons/check.svg");       onClicked: root.kde.sendClipboard() }
            Action { title: i18n("Browse files");   iconName: Qt.resolvedUrl("../icons/apps.svg");        onClicked: root.kde.browse() }
            Action { title: i18n("Messages");       iconName: Qt.resolvedUrl("../icons/custom.svg");      onClicked: root.kde.openMessages() }
        }
    }
}
