import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

// Brightness page: the brightness slider plus the eye-comfort controls that
// belong with it (Night Light, colour temperature, dark mode).
Item {
    id: root

    property var system: null          // SystemBackend
    property int minPercent: 1
    property int stepPercent: 5
    signal back()
    signal openSettings()

    ColumnLayout {
        anchors.fill: parent
        spacing: 16

        PanelHeader {
            title: i18n("Brightness")
            onBack: root.back()
        }

        BrightnessSlider {
            Layout.fillWidth: true
            Layout.preferredHeight: 56
            minPercent: root.minPercent
            stepPercent: root.stepPercent
        }

        PixelLabel {
            text: i18n("Night Light")
            font.pixelSize: 13
            font.bold: true
            opacity: 0.7
            Layout.leftMargin: 8
            Layout.topMargin: 8
        }

        PillButton {
            Layout.fillWidth: true
            Layout.preferredHeight: 64
            title: i18n("Night Light")
            subtitle: root.system && root.system.nightLightOn ? i18n("On") : i18n("Off")
            iconName: Qt.resolvedUrl("../icons/nightlight.svg")
            isActive: root.system ? root.system.nightLightOn : false
            onClicked: root.system.toggleNightLight()
        }

        LevelSlider {
            Layout.fillWidth: true
            Layout.preferredHeight: 56
            enabled: root.system ? root.system.nightLightOn : false
            value: root.system ? (root.system.nightTemperature - 1000) / 5500 : 0.5
            wheelStep: 0.05
            showPercent: false
            valueText: root.system ? i18n("%1 K", root.system.nightTemperature) : ""
            iconSource: Qt.resolvedUrl("../icons/nightlight.svg")
            label: i18n("Colour temperature")
            subtitle: i18n("Warmer  ←  →  Cooler")
            onMoved: v => root.system.setNightTemperature(1000 + v * 5500)
        }

        PillButton {
            Layout.fillWidth: true
            Layout.preferredHeight: 64
            visible: root.system ? root.system.darkModeAvailable : false
            title: i18n("Dark mode")
            subtitle: root.system && root.system.darkModeOn ? i18n("On") : i18n("Off")
            iconName: Qt.resolvedUrl("../icons/darkmode.svg")
            isActive: root.system ? root.system.darkModeOn : false
            onClicked: root.system.toggleDarkMode()
        }

        Item { Layout.fillHeight: true }

        PillButton {
            Layout.fillWidth: true
            Layout.preferredHeight: 52
            title: i18n("Display settings")
            iconName: Qt.resolvedUrl("../icons/settings.svg")
            onClicked: root.openSettings()
        }
    }
}
