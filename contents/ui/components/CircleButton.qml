import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

Rectangle {
    id: root

    property string iconName: ""
    property string toolTip: ""
    property int size: 48
    property int iconSize: 24
    property color iconColor: Kirigami.Theme.textColor

    signal clicked()

    implicitWidth: size
    implicitHeight: size
    radius: width / 2
    color: Kirigami.ColorUtils.tintWithAlpha(Kirigami.Theme.backgroundColor, Kirigami.Theme.textColor, 0.14)
    opacity: enabled ? 1 : 0.4
    scale: area.pressed ? 0.9 : 1.0

    Behavior on color { ColorAnimation { duration: 200 } }
    Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }

    Accessible.role: Accessible.Button
    Accessible.name: toolTip || iconName

    Rectangle {
        anchors.fill: parent
        radius: parent.radius
        color: root.iconColor
        opacity: area.pressed ? 0.16 : (area.containsMouse ? 0.08 : 0)
        Behavior on opacity { NumberAnimation { duration: 120 } }
    }

    PixelIcon {
        anchors.centerIn: parent
        source: root.iconName
        size: root.iconSize
        color: root.iconColor
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }

    QQC2.ToolTip.visible: area.containsMouse && root.toolTip.length > 0
    QQC2.ToolTip.text: root.toolTip
    QQC2.ToolTip.delay: Kirigami.Units.toolTipDelay
}
