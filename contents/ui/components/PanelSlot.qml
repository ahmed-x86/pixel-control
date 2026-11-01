import QtQuick

// A full-size page inside the popup that slides / fades in when `shown`.
// Put the page content inside; it fills the slot.
Item {
    id: slot

    property bool shown: false

    anchors.fill: parent
    anchors.margins: 24

    opacity: shown ? 1 : 0
    scale: shown ? 1 : 0.96
    transform: Translate {
        x: slot.shown ? 0 : 40
        Behavior on x { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }
    }
    visible: opacity > 0
    enabled: shown

    Behavior on opacity { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }
    Behavior on scale { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }
}
