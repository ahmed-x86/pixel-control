import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

// Pill tile (Internet / Bluetooth / Power mode ...).
//   clicked         -> main action (usually a toggle)
//   chevronClicked  -> open the details panel (only when `showChevron`)
//   rightClicked    -> secondary action (also press-and-hold)
Rectangle {
    id: root

    readonly property bool isPill: true

    property string title: ""
    property string subtitle: ""
    property string iconName: ""
    property bool isActive: false
    property bool showChevron: false
    property bool busy: false
    property bool style17: false        // Android 17 look: icon chip on the left
    property bool soft: false           // with style17: small subtle chip instead of the inverted one
    readonly property real chipSize: Math.round(height * (soft ? 0.56 : 0.62))

    property color activeColor: Kirigami.Theme.highlightColor
    property color inactiveColor: Kirigami.Theme.alternateBackgroundColor
    property color activeTextColor: Kirigami.Theme.highlightedTextColor
    property color inactiveTextColor: Kirigami.Theme.textColor
    readonly property color contentColor: isActive ? activeTextColor : inactiveTextColor

    signal clicked()
    signal chevronClicked()
    signal rightClicked()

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

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor
        onClicked: mouse => {
            if (mouse.button === Qt.RightButton)
                root.rightClicked();
            else
                root.clicked();
        }
        onPressAndHold: root.rightClicked()
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: root.style17 ? Math.round((root.height - root.chipSize) / 2) : 22
        anchors.rightMargin: root.showChevron ? 6 : 18
        spacing: 12

        Item {
            Layout.alignment: Qt.AlignVCenter
            Layout.preferredWidth: root.style17 ? root.chipSize : 24
            Layout.preferredHeight: Layout.preferredWidth

            Rectangle {
                visible: root.style17
                anchors.fill: parent
                radius: (root.isActive && !root.soft) ? width * 0.32 : width / 2
                color: root.soft
                       ? Kirigami.ColorUtils.tintWithAlpha(root.isActive ? root.activeColor : root.inactiveColor,
                                                           root.contentColor, root.isActive ? 0.22 : 0.16)
                       : root.contentColor
                Behavior on radius { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
                Behavior on color { ColorAnimation { duration: 200 } }
            }
            PixelIcon {
                anchors.centerIn: parent
                source: root.iconName
                size: 24
                color: (root.style17 && !root.soft)
                       ? (root.isActive ? root.activeColor : root.inactiveColor)
                       : root.contentColor
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter
            spacing: 0

            PixelLabel {
                Layout.fillWidth: true
                text: root.title
                font.pixelSize: 16
                font.bold: !root.soft
                font.weight: root.soft ? Font.Medium : Font.Bold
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

        // Separate hit area: tapping the arrow opens the panel, tapping the
        // rest of the pill toggles.
        Item {
            visible: root.showChevron
            Layout.preferredWidth: 44
            Layout.fillHeight: true

            PixelIcon {
                anchors.centerIn: parent
                source: Qt.resolvedUrl("../icons/chevron-right.svg")
                size: 20
                color: root.contentColor
            }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: root.chevronClicked()
            }
        }
    }

    QQC2.BusyIndicator {
        anchors.right: parent.right
        anchors.rightMargin: 16
        anchors.verticalCenter: parent.verticalCenter
        width: 28
        height: 28
        running: root.busy
        visible: root.busy
    }
}
