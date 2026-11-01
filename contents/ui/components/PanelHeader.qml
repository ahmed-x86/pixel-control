import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

// Shared header for every sub-panel: back button, title, optional action
// button on the right (e.g. refresh).
RowLayout {
    id: root

    property string title: ""
    property string actionIcon: ""        // empty = no action button
    property string actionToolTip: ""

    signal back()
    signal action()

    Layout.fillWidth: true
    spacing: 12

    CircleButton {
        size: 44
        iconName: Qt.resolvedUrl("../icons/chevron-left.svg")
        toolTip: i18n("Back")
        onClicked: root.back()
    }
    PixelLabel {
        Layout.fillWidth: true
        text: root.title
        font.pixelSize: 24
        font.bold: true
        color: Kirigami.Theme.textColor
        elide: Text.ElideRight
    }
    CircleButton {
        visible: root.actionIcon.length > 0
        size: 44
        iconName: root.actionIcon
        toolTip: root.actionToolTip
        onClicked: root.action()
    }
}
