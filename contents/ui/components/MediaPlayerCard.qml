import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami
import org.kde.plasma.private.mpris as Mpris

Item {
    id: root

    implicitWidth: 372
    implicitHeight: 140

    readonly property real cornerRadius: 28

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
    // White over album art, theme text colour otherwise.
    readonly property color fg: hasArt ? "white" : Kirigami.Theme.textColor

    // MPRIS does not push position updates; poll while playing.
    Timer {
        interval: 1000
        repeat: true
        running: root.isPlaying && root.visible
        onTriggered: {
            if (root.hasPlayer && typeof root.player.updatePosition === "function")
                root.player.updatePosition();
        }
    }

    // --- Background (rounded, with real corner clipping) -------------------
    Rectangle {
        anchors.fill: parent
        radius: root.cornerRadius
        color: Kirigami.ColorUtils.tintWithAlpha(Kirigami.Theme.backgroundColor, Kirigami.Theme.textColor, 0.12)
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

    // --- Content ----------------------------------------------------------
    RowLayout {
        anchors.fill: parent
        spacing: 0

        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.margins: 16
            spacing: 2

            Item { Layout.fillHeight: true }

            PlasmaComponents.Label {
                Layout.fillWidth: true
                text: root.trackTitle
                font.pixelSize: 18
                font.weight: Font.DemiBold
                color: root.fg
                elide: Text.ElideRight
            }
            PlasmaComponents.Label {
                Layout.fillWidth: true
                text: root.artistName
                font.pixelSize: 14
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
                    iconName: "media-skip-backward"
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
                    iconName: "media-skip-forward"
                    iconColor: root.fg
                    toolTip: i18n("Next")
                    enabled: root.hasPlayer
                    onClicked: root.player.Next()
                }
            }
        }

        // Output / play panel: inset + rounded so it never pokes past the card corners.
        Rectangle {
            Layout.preferredWidth: 112
            Layout.fillHeight: true
            Layout.margins: 8
            radius: root.cornerRadius - 8
            color: Qt.rgba(root.fg.r, root.fg.g, root.fg.b, 0.12)

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 12

                Item { Layout.fillHeight: true }

                Rectangle {
                    Layout.alignment: Qt.AlignHCenter
                    Layout.preferredWidth: 88
                    Layout.preferredHeight: 24
                    radius: 12
                    color: Kirigami.Theme.highlightColor

                    RowLayout {
                        anchors.centerIn: parent
                        spacing: 4
                        PixelIcon {
                            source: "computer-symbolic"
                            size: 12
                            color: Kirigami.Theme.highlightedTextColor
                        }
                        PlasmaComponents.Label {
                            text: i18n("This device")
                            font.pixelSize: 10
                            color: Kirigami.Theme.highlightedTextColor
                        }
                    }
                }

                CircleButton {
                    Layout.alignment: Qt.AlignHCenter
                    size: 56
                    iconSize: 28
                    color: Kirigami.Theme.highlightColor
                    iconName: root.isPlaying ? "media-playback-pause" : "media-playback-start"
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
