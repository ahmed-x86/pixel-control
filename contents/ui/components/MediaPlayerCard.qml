import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import QtQuick.Controls as QQC2
import org.kde.plasma.plasmoid
import org.kde.kirigami as Kirigami
import org.kde.plasma.private.mpris as Mpris
import "../js/audio.js" as Audio

// Now-playing card (MPRIS).
//  * previous / next track (or -/+ N seconds, see Settings -> Media)
//  * click the progress bar to seek, scroll over it to nudge
//  * play / pause
//  * the player chip shows WHICH app is playing; click it to bring that app
//    to the front (or to switch player when several are running)
Item {
    id: root

    Layout.fillWidth: true
    Layout.preferredHeight: 148
    implicitHeight: 148

    readonly property real cornerRadius: 32

    // ---- settings -------------------------------------------------------------
    readonly property var cfg: Plasmoid.configuration
    readonly property int visibilityConfig: cfg.mediaPlayerVisibility !== undefined ? cfg.mediaPlayerVisibility : 1
    readonly property bool skipSeconds: cfg.mediaSkipMode === 1
    readonly property int seekStepSec: cfg.mediaSeekStep > 0 ? cfg.mediaSeekStep : 5
    readonly property bool showTime: cfg.mediaShowTime !== false
    readonly property real artOpacity: (cfg.mediaArtOpacity !== undefined ? cfg.mediaArtOpacity : 60) / 100

    Mpris.Mpris2Model { id: mpris2Model }

    readonly property var player: mpris2Model.currentPlayer
    readonly property bool hasPlayer: player !== null && player !== undefined
    readonly property bool isPlaying: hasPlayer && player.playbackStatus === Mpris.PlaybackStatus.Playing
    readonly property bool hasActiveMedia: hasPlayer && player.playbackStatus !== Mpris.PlaybackStatus.Stopped

    visible: {
        if (visibilityConfig === 2) return false;
        if (visibilityConfig === 1) return hasActiveMedia;
        return true;
    }

    // ---- track data -----------------------------------------------------------
    readonly property string artUrl: hasPlayer && player.artUrl ? String(player.artUrl) : ""
    readonly property bool hasArt: artUrl !== ""
    readonly property string trackTitle: hasPlayer && player.track ? player.track : i18n("No media playing")
    readonly property string artistName: hasPlayer && player.artist ? player.artist : ""
    readonly property string identity: hasPlayer && player.identity ? player.identity : i18n("Media")
    readonly property real length: hasPlayer && player.length > 0 ? player.length : 0
    readonly property real position: hasPlayer && player.position > 0 ? player.position : 0
    readonly property real progress: length > 0 ? Math.max(0, Math.min(1, position / length)) : 0
    readonly property color fg: hasArt ? "white" : Kirigami.Theme.textColor

    function canDo(prop) {            // MPRIS "canX" flags are optional: treat unknown as allowed
        return hasPlayer && player[prop] !== false;
    }

    function seekBy(us) {
        if (!hasPlayer)
            return;
        if (typeof player.Seek === "function")
            player.Seek(us);
        else
            player.position = Math.max(0, Math.min(length, player.position + us));
    }

    function seekToRatio(r) {
        if (!hasPlayer || length <= 0 || !canDo("canSeek"))
            return;
        player.position = Math.round(Math.max(0, Math.min(1, r)) * length);
    }

    function leftAction() {
        if (skipSeconds) seekBy(-seekStepSec * 1000000);
        else if (hasPlayer) player.Previous();
    }
    function rightAction() {
        if (skipSeconds) seekBy(seekStepSec * 1000000);
        else if (hasPlayer) player.Next();
    }

    function chipAction() {
        if (!hasPlayer)
            return;
        if (typeof player.Raise === "function" && player.canRaise !== false) {
            player.Raise();
        } else if (mpris2Model.rowCount() > 1 && mpris2Model.currentIndex !== undefined) {
            mpris2Model.currentIndex = (mpris2Model.currentIndex + 1) % mpris2Model.rowCount();
        }
    }

    Timer {
        interval: 1000
        repeat: true
        running: root.isPlaying && root.visible
        onTriggered: {
            if (root.hasPlayer && typeof root.player.updatePosition === "function")
                root.player.updatePosition();
        }
    }

    // ---- background + album art ---------------------------------------------------
    Rectangle {
        anchors.fill: parent
        radius: root.cornerRadius
        color: Kirigami.Theme.alternateBackgroundColor
    }

    Image {
        id: art
        anchors.fill: parent
        source: root.artUrl
        sourceSize.width: 400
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
        opacity: root.artOpacity
        visible: root.hasArt
    }
    Rectangle {
        anchors.fill: parent
        radius: root.cornerRadius
        color: Qt.rgba(0, 0, 0, 0.4)
        visible: root.hasArt
    }

    // ---- content ----------------------------------------------------------------------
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
                    toolTip: root.skipSeconds ? i18n("-%1 seconds", root.seekStepSec) : i18n("Previous track")
                    enabled: root.hasPlayer && (root.skipSeconds || root.canDo("canGoPrevious"))
                    onClicked: root.leftAction()
                }

                // Progress bar: click to seek, wheel to nudge.
                Item {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 24

                    Rectangle {
                        id: bar
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width
                        height: barArea.containsMouse || barArea.pressed ? 6 : 4
                        radius: height / 2
                        color: Qt.rgba(root.fg.r, root.fg.g, root.fg.b, 0.3)
                        Behavior on height { NumberAnimation { duration: 100 } }

                        Rectangle {
                            width: parent.width * root.progress
                            height: parent.height
                            radius: parent.radius
                            color: root.fg
                        }
                    }

                    MouseArea {
                        id: barArea
                        anchors.fill: parent
                        hoverEnabled: true
                        enabled: root.hasPlayer && root.length > 0
                        cursorShape: Qt.PointingHandCursor
                        onClicked: mouse => root.seekToRatio(mouse.x / width)
                        onWheel: wheel => root.seekBy((wheel.angleDelta.y > 0 ? 1 : -1) * root.seekStepSec * 1000000)

                        QQC2.ToolTip.visible: containsMouse && root.showTime && root.length > 0
                        QQC2.ToolTip.text: Audio.formatTime(root.position) + " / " + Audio.formatTime(root.length)
                        QQC2.ToolTip.delay: 300
                    }
                }

                CircleButton {
                    size: 32
                    iconSize: 20
                    color: "transparent"
                    iconName: Qt.resolvedUrl("../icons/media-skip-forward.svg")
                    iconColor: root.fg
                    toolTip: root.skipSeconds ? i18n("+%1 seconds", root.seekStepSec) : i18n("Next track")
                    enabled: root.hasPlayer && (root.skipSeconds || root.canDo("canGoNext"))
                    onClicked: root.rightAction()
                }
            }
        }

        // ---- side panel: player chip + play/pause -----------------------------------------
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
                    id: chip
                    Layout.alignment: Qt.AlignHCenter
                    Layout.preferredWidth: 92
                    Layout.preferredHeight: 26
                    radius: 13
                    color: Kirigami.Theme.highlightColor
                    opacity: root.hasPlayer ? 1 : 0.5

                    PixelLabel {
                        anchors.fill: parent
                        anchors.leftMargin: 8
                        anchors.rightMargin: 8
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        text: root.identity
                        font.pixelSize: 11
                        font.weight: Font.Medium
                        color: Kirigami.Theme.highlightedTextColor
                        elide: Text.ElideRight
                    }
                    MouseArea {
                        anchors.fill: parent
                        enabled: root.hasPlayer
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.chipAction()
                        QQC2.ToolTip.visible: containsMouse
                        QQC2.ToolTip.text: i18n("Open %1", root.identity)
                        QQC2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        hoverEnabled: true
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
