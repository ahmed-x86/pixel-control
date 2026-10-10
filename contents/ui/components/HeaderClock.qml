import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

Item {
    id: root

    property bool wifiOn: false
    property bool bluetoothOn: false
    property bool batteryPresent: false
    property int batteryPercent: 0
    property bool batteryCharging: false

    property date now: new Date()

    readonly property string batteryIcon: {
        return Qt.resolvedUrl("../icons/" + (batteryCharging ? "battery-charging.svg" : "battery-full.svg"));
    }

    implicitHeight: clockContainer.height

    Timer {
        interval: 1000
        repeat: true
        running: root.visible
        triggeredOnStart: true
        onTriggered: root.now = new Date()
    }

    // القسم الأيسر: الساعة والتاريخ
    Item {
        id: clockContainer
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.topMargin: -12 // دفع قسم الساعة بالكامل للأعلى
        width: childrenRect.width
        height: childrenRect.height

        PixelLabel {
            id: timeText
            anchors.top: parent.top
            text: Qt.formatTime(root.now, Qt.locale().timeFormat(Locale.ShortFormat))
            font.pixelSize: 64
            font.weight: Font.Normal
            color: Kirigami.Theme.textColor
            lineHeight: 0.8 // تقليل المساحة الفارغة داخل الخط نفسه
        }
        
        PixelLabel {
            anchors.top: timeText.bottom
            anchors.topMargin: -8 // سحب التاريخ للأعلى ليلتصق بالساعة
            text: Qt.formatDate(root.now, "dddd, d MMMM")
            font.pixelSize: 15
            font.weight: Font.Medium
            color: Kirigami.Theme.textColor
            opacity: 0.7
        }
    }

    // القسم الأيمن: أيقونات الحالة
    RowLayout {
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.topMargin: 12
        spacing: 12

        PixelIcon {
            source: Qt.resolvedUrl("../icons/wifi.svg")
            size: 18
            color: Kirigami.Theme.textColor
            visible: root.wifiOn
        }
        
        PixelIcon {
            source: Qt.resolvedUrl("../icons/bluetooth.svg")
            size: 18
            color: Kirigami.Theme.textColor
            visible: root.bluetoothOn
        }

        RowLayout {
            spacing: 6
            visible: root.batteryPresent

            PixelIcon {
                source: root.batteryIcon
                size: 20
                color: Kirigami.Theme.textColor
            }
            PixelLabel {
                text: i18n("%1%", root.batteryPercent)
                font.pixelSize: 14
                font.weight: Font.Medium
                color: Kirigami.Theme.textColor
            }
        }
    }
}