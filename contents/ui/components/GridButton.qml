import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

// A grid cell that stretches horizontally; the visible circle is always square
// (min of cell width/height), so there is no width<->height binding loop.
Item {
    id: root

    property string iconName: ""
    property string label: ""
    property bool isActive: false

    signal clicked()

    Layout.fillWidth: true
    Layout.preferredHeight: 72
    implicitWidth: 72
    implicitHeight: 72

    Accessible.role: Accessible.Button
    Accessible.name: label
    Accessible.checked: isActive

    Rectangle {
        id: bg
        anchors.centerIn: parent
        width: Math.min(root.width, root.height)
        height: width
        // Pixel-style shape morph: circle when off, squircle when on.
        radius: root.isActive ? width * 0.32 : width / 2
        color: root.isActive
               ? Kirigami.Theme.highlightColor
               : Kirigami.ColorUtils.tintWithAlpha(Kirigami.Theme.backgroundColor, Kirigami.Theme.textColor, 0.12)

        Behavior on radius { NumberAnimation { duration: Kirigami.Units.shortDuration; easing.type: Easing.OutCubic } }
        Behavior on color { ColorAnimation { duration: Kirigami.Units.shortDuration } }

        Rectangle {
            anchors.fill: parent
            radius: parent.radius
            color: icon.color
            opacity: area.pressed ? 0.16 : (area.containsMouse ? 0.08 : 0)
        }

        PixelIcon {
            id: icon
            anchors.centerIn: parent
            source: root.iconName
            size: 24
            color: root.isActive ? Kirigami.Theme.highlightedTextColor : Kirigami.Theme.textColor
        }

        MouseArea {
            id: area
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.clicked()
        }
    }

    QQC2.ToolTip.visible: area.containsMouse && root.label.length > 0
    QQC2.ToolTip.text: root.label
    QQC2.ToolTip.delay: Kirigami.Units.toolTipDelay
}
