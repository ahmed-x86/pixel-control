import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

// Per-tile options. (Which tiles exist and in which order: Layout page.)
KCM.SimpleKCM {
    id: page

    property alias cfg_screenshotMode: shotCombo.currentIndex
    property alias cfg_screenshotDelay: shotDelay.value
    property alias cfg_recordMode: recCombo.currentIndex
    property alias cfg_nightLightTemperature: nlSpin.value
    property alias cfg_darkScheme: darkField.text
    property alias cfg_lightScheme: lightField.text
    property alias cfg_custom1Label: c1Label.text
    property alias cfg_custom1Icon: c1Icon.text
    property alias cfg_custom1Command: c1Cmd.text
    property alias cfg_custom2Label: c2Label.text
    property alias cfg_custom2Icon: c2Icon.text
    property alias cfg_custom2Command: c2Cmd.text

    Kirigami.FormLayout {
        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: i18n("Screenshot") }

        QQC2.ComboBox {
            id: shotCombo
            Kirigami.FormData.label: i18n("Capture:")
            model: [
                i18n("Rectangular region"),
                i18n("Full screen (all monitors)"),
                i18n("Active window"),
                i18n("Window under cursor"),
                i18n("Current monitor"),
                i18n("Open Spectacle")
            ]
        }
        QQC2.SpinBox {
            id: shotDelay
            Kirigami.FormData.label: i18n("Delay:")
            from: 0; to: 5000; stepSize: 100
            textFromValue: (v) => i18n("%1 ms", v)
            valueFromText: (t) => parseInt(t)
        }
        QQC2.Label {
            text: i18n("The delay lets the popup close before the picture is taken.")
            opacity: 0.7
            wrapMode: Text.WordWrap
            Layout.maximumWidth: Kirigami.Units.gridUnit * 22
        }

        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: i18n("Screen record") }

        QQC2.ComboBox {
            id: recCombo
            Kirigami.FormData.label: i18n("Record:")
            model: [i18n("Rectangular region"), i18n("Full screen"), i18n("A window")]
        }
        QQC2.Label {
            text: i18n("Uses Spectacle (24.02 or newer). Tap the tile again, or the Spectacle tray icon, to stop.")
            opacity: 0.7
            wrapMode: Text.WordWrap
            Layout.maximumWidth: Kirigami.Units.gridUnit * 22
        }

        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: i18n("Night Light") }

        QQC2.SpinBox {
            id: nlSpin
            Kirigami.FormData.label: i18n("Temperature:")
            from: 0; to: 6500; stepSize: 100
            textFromValue: (v) => v === 0 ? i18n("System setting") : i18n("%1 K", v)
            valueFromText: (t) => parseInt(t) || 0
        }
        QQC2.Label {
            text: i18n("When set (1000–6500 K), turning the tile on also applies this temperature.")
            opacity: 0.7
            wrapMode: Text.WordWrap
            Layout.maximumWidth: Kirigami.Units.gridUnit * 22
        }

        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: i18n("Dark mode") }

        QQC2.TextField {
            id: darkField
            Kirigami.FormData.label: i18n("Dark colour scheme:")
            placeholderText: "BreezeDark"
        }
        QQC2.TextField {
            id: lightField
            Kirigami.FormData.label: i18n("Light colour scheme:")
            placeholderText: "BreezeLight"
        }
        QQC2.Label {
            text: i18n("Names as listed by: plasma-apply-colorscheme --list-schemes")
            opacity: 0.7
            wrapMode: Text.WordWrap
            Layout.maximumWidth: Kirigami.Units.gridUnit * 22
        }

        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: i18n("Custom tile 1") }
        QQC2.TextField { id: c1Label; Kirigami.FormData.label: i18n("Label:") }
        QQC2.TextField { id: c1Icon; Kirigami.FormData.label: i18n("Icon name:"); placeholderText: "system-run" }
        QQC2.TextField { id: c1Cmd; Kirigami.FormData.label: i18n("Command:"); placeholderText: "konsole" }

        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: i18n("Custom tile 2") }
        QQC2.TextField { id: c2Label; Kirigami.FormData.label: i18n("Label:") }
        QQC2.TextField { id: c2Icon; Kirigami.FormData.label: i18n("Icon name:"); placeholderText: "system-run" }
        QQC2.TextField { id: c2Cmd; Kirigami.FormData.label: i18n("Command:"); placeholderText: "dolphin" }

        QQC2.Label {
            text: i18n("Add the custom tiles on the Layout page. A tile without a command stays hidden.")
            opacity: 0.7
            wrapMode: Text.WordWrap
            Layout.maximumWidth: Kirigami.Units.gridUnit * 22
        }
    }
}
