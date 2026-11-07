import QtQuick

// Speaker volume slider bound to an AudioBackend. Used inline on the main page,
// in the Sound page and in the "All sliders" page.
LevelSlider {
    id: root
    sliderId: "volume"

    property var audio: null
    property int step: 5

    readonly property int maxVol: audio ? audio.maxVolume : 100
    readonly property bool isMuted: audio ? audio.muted : false
    readonly property int percent: audio ? audio.volume : 0

    value: percent / maxVol
    displayScale: maxVol
    wheelStep: step / maxVol
    muted: isMuted
    iconClickable: true
    label: isMuted ? i18n("Unmute") : i18n("Mute")
    iconSource: Qt.resolvedUrl("../icons/" + (isMuted || percent === 0 ? "volume-off"
                               : (percent < 40 ? "volume-low" : "volume-high")) + ".svg")
    onMoved: v => { if (audio) audio.setVolume(v * maxVol); }
    onIconClicked: { if (audio) audio.toggleMute(); }
}
