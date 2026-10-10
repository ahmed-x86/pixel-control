import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

// Grid tile. The visible shape is always square: a circle when off, a squircle
// when on. Inactive tiles use a solid elevated surface with full-contrast icon
// (no more "disabled" look); active tiles use the accent colour.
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
        radius: root.isActive ? width * 0.36 : width / 2
        scale: area.pressed ? 0.9 : 1.0
        color: root.isActive
               ? Kirigami.Theme.highlightColor
               : Kirigami.ColorUtils.tintWithAlpha(Kirigami.Theme.backgroundColor, Kirigami.Theme.textColor, 0.14)

        Behavior on radius { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
        Behavior on color { ColorAnimation { duration: 200 } }
        Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }

        Rectangle {
            anchors.fill: parent
            radius: parent.radius
            color: icon.color
            opacity: area.pressed ? 0.16 : (area.containsMouse ? 0.08 : 0)
            Behavior on opacity { NumberAnimation { duration: 120 } }
        }

        PixelIcon {
            id: icon
            anchors.centerIn: parent
            source: root.iconName
            size: 26
            opacity: 1
            color: root.isActive ? Kirigami.Theme.highlightedTextColor : Kirigami.Theme.textColor
            Behavior on color { ColorAnimation { duration: 200 } }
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
