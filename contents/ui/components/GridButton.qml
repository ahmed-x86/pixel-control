import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

// Round tile. A circle when off, a squircle when on. Colours come from the
// current theme (the old version hard-coded a dark grey, which looked wrong on
// light themes).
//   clicked        -> main action
//   rightClicked   -> secondary action (also triggered by press-and-hold for touch)
Item {
    id: root

    readonly property bool isPill: false

    property string iconName: ""
    property string label: ""
    property string subtitle: ""
    property bool isActive: false
    property bool busy: false
    property bool showLabel: false
    property int labelHeight: 22
    property bool style17: false        // Android 17 look: soft square tile + icon chip
    readonly property color fgColor: isActive ? Kirigami.Theme.highlightedTextColor : Kirigami.Theme.textColor
    property bool themeIcon: false      // iconName is a theme icon name instead of an svg url

    signal clicked()
    signal rightClicked()

    Layout.fillWidth: true
    implicitWidth: 72
    implicitHeight: 72 + (showLabel ? labelHeight : 0)

    Accessible.role: Accessible.Button
    Accessible.name: label
    Accessible.checked: isActive

    opacity: enabled ? 1 : 0.45

    Rectangle {
        id: bg
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: Math.min(root.width, root.height - (root.showLabel ? root.labelHeight : 0))
        height: width
        radius: root.style17 ? width * 0.36
                             : (root.isActive ? width * 0.36 : width / 2)
        scale: area.pressed ? 0.9 : 1.0
        color: root.isActive
               ? Kirigami.Theme.highlightColor
               : Kirigami.Theme.alternateBackgroundColor

        Behavior on radius { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
        Behavior on color { ColorAnimation { duration: 200 } }
        Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }

        Rectangle {
            anchors.fill: parent
            radius: parent.radius
            color: root.fgColor
            opacity: area.pressed ? 0.16 : (area.containsMouse ? 0.08 : 0)
            Behavior on opacity { NumberAnimation { duration: 120 } }
        }

        // Android 17: the icon sits on a lighter chip inside the tile.
        Rectangle {
            visible: root.style17
            anchors.centerIn: parent
            width: Math.round(parent.width * 0.62)
            height: width
            radius: root.isActive ? width * 0.32 : width / 2
            color: root.fgColor
            Behavior on radius { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
            Behavior on color { ColorAnimation { duration: 200 } }
        }

        PixelIcon {
            id: icon
            anchors.centerIn: parent
            source: root.iconName
            size: root.style17 ? 22 : 26
            color: root.style17
                   ? (root.isActive ? Kirigami.Theme.highlightColor : Kirigami.Theme.alternateBackgroundColor)
                   : root.fgColor
            Behavior on color { ColorAnimation { duration: 200 } }
            opacity: root.busy ? 0.5 : 1
        }

        QQC2.BusyIndicator {
            anchors.centerIn: parent
            width: 40
            height: 40
            running: root.busy
            visible: root.busy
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
    }

    PixelLabel {
        visible: root.showLabel
        anchors.top: bg.bottom
        anchors.topMargin: 4
        anchors.horizontalCenter: parent.horizontalCenter
        width: parent.width + 8
        horizontalAlignment: Text.AlignHCenter
        text: root.label
        font.pixelSize: 12
        elide: Text.ElideRight
        opacity: 0.85
    }

    QQC2.ToolTip.visible: area.containsMouse && (root.label.length > 0)
    QQC2.ToolTip.text: root.subtitle.length > 0 ? root.label + " — " + root.subtitle : root.label
    QQC2.ToolTip.delay: Kirigami.Units.toolTipDelay
}
