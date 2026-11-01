import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

// One selectable row in a panel list (devices, networks, power actions ...).
Rectangle {
    id: root

    property string iconSource: ""
    property string title: ""
    property string subtitle: ""
    property bool highlighted: false          // e.g. connected / default device
    property bool showCheck: false
    property bool dangerous: false
    property bool busy: false
    property int rowHeight: 60
    default property alias extra: extraRow.data

    signal clicked()

    implicitHeight: rowHeight
    radius: 24
    scale: area.pressed ? 0.97 : 1.0
    color: highlighted
           ? Kirigami.ColorUtils.tintWithAlpha(Kirigami.Theme.backgroundColor, Kirigami.Theme.highlightColor, 0.3)
           : (area.containsMouse
              ? Kirigami.ColorUtils.tintWithAlpha(Kirigami.Theme.backgroundColor, Kirigami.Theme.textColor, 0.10)
              : "transparent")
    opacity: enabled ? 1 : 0.5

    Behavior on color { ColorAnimation { duration: 200 } }
    Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }

    Accessible.role: Accessible.Button
    Accessible.name: title

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 16
        anchors.rightMargin: 12
        spacing: 14

        PixelIcon {
            visible: root.iconSource.length > 0
            source: root.iconSource
            size: 24
            color: root.dangerous ? Kirigami.Theme.negativeTextColor : Kirigami.Theme.textColor
        }
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0
            PixelLabel {
                Layout.fillWidth: true
                text: root.title
                font.pixelSize: 15
                font.weight: root.highlighted ? Font.Bold : Font.Medium
                color: root.dangerous ? Kirigami.Theme.negativeTextColor : Kirigami.Theme.textColor
                elide: Text.ElideRight
            }
            PixelLabel {
                Layout.fillWidth: true
                visible: root.subtitle.length > 0
                text: root.subtitle
                font.pixelSize: 12
                font.weight: Font.Medium
                color: Kirigami.Theme.textColor
                opacity: 0.7
                elide: Text.ElideRight
            }
        }
        RowLayout { id: extraRow; spacing: 8 }
        PixelIcon {
            visible: root.showCheck
            source: Qt.resolvedUrl("../icons/check.svg")
            size: 20
            color: Kirigami.Theme.highlightColor
        }
    }
}
