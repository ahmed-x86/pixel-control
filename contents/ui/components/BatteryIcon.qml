import QtQuick
import org.kde.kirigami as Kirigami

// Battery drawn with plain rectangles so the fill really reflects the charge
// (the old header always showed a full battery icon).
Item {
    id: root

    property int percent: 100
    property bool charging: false
    property int lowThreshold: 20
    property color color: Kirigami.Theme.textColor

    readonly property bool low: percent <= lowThreshold && !charging
    readonly property color fillColor: low ? Kirigami.Theme.negativeTextColor
                                           : (charging ? Kirigami.Theme.positiveTextColor : color)

    implicitWidth: 24
    implicitHeight: 14

    Rectangle {
        id: body
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width - 3
        height: parent.height
        radius: 3.5
        color: "transparent"
        border.width: 1.5
        border.color: root.color
        opacity: 0.9

        Rectangle {
            x: 2.5
            y: 2.5
            height: parent.height - 5
            width: Math.max(2, (parent.width - 5) * Math.max(0, Math.min(100, root.percent)) / 100)
            radius: 1.5
            color: root.fillColor
        }
    }
    Rectangle {
        anchors.left: body.right
        anchors.verticalCenter: parent.verticalCenter
        width: 2.5
        height: parent.height * 0.4
        radius: 1
        color: root.color
        opacity: 0.9
    }
}
