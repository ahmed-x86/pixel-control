import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

Rectangle {
    id: root

    property string title: ""
    property string subtitle: ""
    property string iconName: ""
    property bool isActive: false

    // Defaults follow the user's Plasma accent ("Material You"-style dynamic colour).
    property color activeColor: Kirigami.Theme.highlightColor
    property color inactiveColor: Kirigami.ColorUtils.tintWithAlpha(Kirigami.Theme.backgroundColor, Kirigami.Theme.textColor, 0.12)
    property color activeTextColor: Kirigami.Theme.highlightedTextColor
    property color inactiveTextColor: Kirigami.Theme.textColor
    readonly property color contentColor: isActive ? activeTextColor : inactiveTextColor

    signal clicked()

    implicitWidth: 160
    implicitHeight: 72
    radius: height / 2
    color: isActive ? activeColor : inactiveColor
    opacity: enabled ? 1 : 0.5
    Behavior on color { ColorAnimation { duration: Kirigami.Units.shortDuration } }

    Accessible.role: Accessible.Button
    Accessible.name: title
    Accessible.checked: isActive

    Rectangle {
        anchors.fill: parent
        radius: parent.radius
        color: root.contentColor
        opacity: area.pressed ? 0.16 : (area.containsMouse ? 0.08 : 0)
        Behavior on opacity { NumberAnimation { duration: Kirigami.Units.shortDuration } }
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 20
        anchors.rightMargin: 20
        spacing: 12

        PixelIcon {
            source: root.iconName
            size: 24
            color: root.contentColor
            Layout.alignment: Qt.AlignVCenter
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter
            spacing: 0

            PlasmaComponents.Label {
                Layout.fillWidth: true
                text: root.title
                font.pixelSize: 16
                font.weight: Font.DemiBold
                color: root.contentColor
                elide: Text.ElideRight
            }
            PlasmaComponents.Label {
                Layout.fillWidth: true
                text: root.subtitle
                font.pixelSize: 13
                color: root.contentColor
                opacity: 0.8
                elide: Text.ElideRight
                visible: root.subtitle.length > 0
            }
        }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
