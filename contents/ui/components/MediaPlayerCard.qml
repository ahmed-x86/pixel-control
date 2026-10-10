import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import org.kde.kirigami as Kirigami
import org.kde.plasma.private.mpris as Mpris

Item {
    id: root

    implicitWidth: 372
    implicitHeight: 148

    readonly property real cornerRadius: 32

    Mpris.Mpris2Model { id: mpris2Model }

    readonly property var player: mpris2Model.currentPlayer
    readonly property bool hasPlayer: player !== null && player !== undefined
    readonly property string artUrl: hasPlayer && player.artUrl ? String(player.artUrl) : ""
    readonly property bool hasArt: artUrl !== ""
    readonly property string trackTitle: hasPlayer && player.track ? player.track : i18n("No media playing")
    readonly property string artistName: hasPlayer && player.artist ? player.artist : ""
    readonly property bool isPlaying: hasPlayer && player.playbackStatus === Mpris.PlaybackStatus.Playing
    readonly property real progress: hasPlayer && player.length > 0
                                     ? Math.max(0, Math.min(1, player.position / player.length)) : 0
    readonly property color fg: hasArt ? "white" : Kirigami.Theme.textColor

    Timer {
        interval: 1000
        repeat: true
        running: root.isPlaying && root.visible
        onTriggered: {
            if (root.hasPlayer && typeof root.player.updatePosition === "function")
                root.player.updatePosition();
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: root.cornerRadius
        color: Kirigami.ColorUtils.tintWithAlpha(Kirigami.Theme.backgroundColor, Kirigami.Theme.textColor, 0.14)
    }

    Image {
        id: art
        anchors.fill: parent
        source: root.artUrl
        sourceSize.width: 600
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        visible: false
    }
    Item {
        id: artMask
        anchors.fill: parent
        visible: false
        layer.enabled: true
        Rectangle { anchors.fill: parent; radius: root.cornerRadius }
    }
    MultiEffect {
        anchors.fill: parent
        source: art
        maskEnabled: true
        maskSource: artMask
        opacity: 0.6
        visible: root.hasArt
    }
    Rectangle {
        anchors.fill: parent
        radius: root.cornerRadius
        color: Qt.rgba(0, 0, 0, 0.4)
        visible: root.hasArt
    }

    RowLayout {
        anchors.fill: parent
        spacing: 0

        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.leftMargin: 22
            Layout.topMargin: 20
            Layout.bottomMargin: 20
            Layout.rightMargin: 8
            spacing: 2

            Item { Layout.fillHeight: true }

            PixelLabel {
                Layout.fillWidth: true
                text: root.trackTitle
                font.pixelSize: 18
                font.bold: true
                color: root.fg
                elide: Text.ElideRight
            }
            PixelLabel {
                Layout.fillWidth: true
                text: root.artistName
                font.pixelSize: 14
                font.weight: Font.Medium
                color: root.fg
                opacity: 0.8
                elide: Text.ElideRight
                visible: text.length > 0
            }

            RowLayout {
                Layout.fillWidth: true
                Layout.topMargin: 8
                spacing: 4

                CircleButton {
                    size: 32
                    iconSize: 20
                    color: "transparent"
                    iconName: Qt.resolvedUrl("../icons/media-skip-backward.svg")
                    iconColor: root.fg
                    toolTip: i18n("Previous")
                    enabled: root.hasPlayer
                    onClicked: root.player.Previous()
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 4
                    radius: 2
                    color: Qt.rgba(root.fg.r, root.fg.g, root.fg.b, 0.3)

                    Rectangle {
                        width: parent.width * root.progress
                        height: parent.height
                        radius: 2
                        color: root.fg
                    }
                }

                CircleButton {
                    size: 32
                    iconSize: 20
                    color: "transparent"
                    iconName: Qt.resolvedUrl("../icons/media-skip-forward.svg")
                    iconColor: root.fg
                    toolTip: i18n("Next")
                    enabled: root.hasPlayer
                    onClicked: root.player.Next()
                }
            }
        }

        Rectangle {
            Layout.preferredWidth: 116
            Layout.fillHeight: true
            Layout.margins: 10
            radius: root.cornerRadius - 10
            color: Qt.rgba(root.fg.r, root.fg.g, root.fg.b, 0.12)

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 12

                Item { Layout.fillHeight: true }

                Rectangle {
                    Layout.alignment: Qt.AlignHCenter
                    Layout.preferredWidth: 92
                    Layout.preferredHeight: 26
                    radius: 13
                    color: Kirigami.Theme.highlightColor

                    RowLayout {
                        anchors.centerIn: parent
                        spacing: 4
                        PixelIcon {
                            source: Qt.resolvedUrl("../icons/computer.svg")
                            size: 12
                            color: Kirigami.Theme.highlightedTextColor
                        }
                        PixelLabel {
                            text: i18n("This device")
                            font.pixelSize: 10
                            font.weight: Font.Medium
                            color: Kirigami.Theme.highlightedTextColor
                        }
                    }
                }

                CircleButton {
                    Layout.alignment: Qt.AlignHCenter
                    size: 56
                    iconSize: 28
                    color: Kirigami.Theme.highlightColor
                    iconName: root.isPlaying ? Qt.resolvedUrl("../icons/media-playback-pause.svg") : Qt.resolvedUrl("../icons/media-playback-start.svg")
                    iconColor: Kirigami.Theme.highlightedTextColor
                    toolTip: root.isPlaying ? i18n("Pause") : i18n("Play")
                    enabled: root.hasPlayer
                    onClicked: root.player.PlayPause()
                }

                Item { Layout.fillHeight: true }
            }
        }
    }
}
