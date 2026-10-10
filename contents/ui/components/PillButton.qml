import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

// Pill tile (Internet / Bluetooth / Power Mode). Press = subtle scale-down,
// state change = animated colour. `showChevron` adds the Android-style arrow
// that signals "tap to open a sub-panel".
Rectangle {
    id: root

    property string title: ""
    property string subtitle: ""
    property string iconName: ""
    property bool isActive: false
    property bool showChevron: false

    property color activeColor: Kirigami.Theme.highlightColor
    property color inactiveColor: Kirigami.ColorUtils.tintWithAlpha(Kirigami.Theme.backgroundColor, Kirigami.Theme.textColor, 0.14)
    property color activeTextColor: Kirigami.Theme.highlightedTextColor
    property color inactiveTextColor: Kirigami.Theme.textColor
    readonly property color contentColor: isActive ? activeTextColor : inactiveTextColor

    signal clicked()

    implicitWidth: 160
    implicitHeight: 72
    radius: Math.max(28, height / 2)
    color: isActive ? activeColor : inactiveColor
    opacity: enabled ? 1 : 0.5
    scale: area.pressed ? 0.95 : 1.0

    Behavior on color { ColorAnimation { duration: 200 } }
    Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }

    Accessible.role: Accessible.Button
    Accessible.name: title
    Accessible.checked: isActive

    Rectangle {
        anchors.fill: parent
        radius: parent.radius
        color: root.contentColor
        opacity: area.pressed ? 0.16 : (area.containsMouse ? 0.08 : 0)
        Behavior on opacity { NumberAnimation { duration: 120 } }
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 22
        anchors.rightMargin: 18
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

            PixelLabel {
                Layout.fillWidth: true
                text: root.title
                font.pixelSize: 16
                font.bold: true
                color: root.contentColor
                elide: Text.ElideRight
            }
            PixelLabel {
                Layout.fillWidth: true
                text: root.subtitle
                font.pixelSize: 13
                font.weight: Font.Medium
                color: root.contentColor
                opacity: 0.8
                elide: Text.ElideRight
                visible: root.subtitle.length > 0
            }
        }

        PixelIcon {
            visible: root.showChevron
            source: Qt.resolvedUrl("../icons/chevron-right.svg")
            size: 20
            color: root.contentColor
            Layout.alignment: Qt.AlignVCenter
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
