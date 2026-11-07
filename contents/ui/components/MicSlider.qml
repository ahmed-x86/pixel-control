import QtQuick

// Microphone slider. Turns into a warning colour while an app is recording.
LevelSlider {
    id: root
    sliderId: "mic"

    property var audio: null
    property int step: 5

    readonly property bool isMuted: audio ? audio.micMuted : false
    readonly property bool inUse: audio ? audio.micInUse : false

    value: (audio ? audio.micVolume : 0) / 100
    wheelStep: step / 100
    muted: isMuted
    warn: inUse && !isMuted
    iconClickable: true
    label: isMuted ? i18n("Unmute microphone") : i18n("Mute microphone")
    subtitle: inUse ? i18n("In use") : ""
    iconSource: Qt.resolvedUrl("../icons/" + (isMuted ? "mic-off" : "mic") + ".svg")
    onMoved: v => { if (audio) audio.setMicVolume(v * 100); }
    onIconClicked: { if (audio) audio.toggleMicMute(); }
}
