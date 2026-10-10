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
    color: Kirigami.ColorUtils.tintWithAlpha(Kirigami.Theme.backgroundColor, Kirigami.Theme.textColor, 0.12)
    opacity: enabled ? 1 : 0.4

    Accessible.role: Accessible.Button
    Accessible.name: toolTip || iconName

    Rectangle {
        anchors.fill: parent
        radius: parent.radius
        color: root.iconColor
        opacity: area.pressed ? 0.16 : (area.containsMouse ? 0.08 : 0)
        Behavior on opacity { NumberAnimation { duration: Kirigami.Units.shortDuration } }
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
