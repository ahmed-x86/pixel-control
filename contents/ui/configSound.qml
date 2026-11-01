import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    id: page

    property alias cfg_showSliderPercent: pctCheck.checked
    property alias cfg_volumeStep: stepSpin.value
    property alias cfg_maxVolume: maxSpin.value
    property alias cfg_audioPollActive: pollActiveSpin.value
    property alias cfg_audioPollIdle: pollIdleSpin.value
    property alias cfg_brightnessMinPercent: minBrightSpin.value
    property alias cfg_brightnessStep: brightStepSpin.value

    Kirigami.FormLayout {
        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: i18n("Sliders") }

        QQC2.CheckBox {
            id: pctCheck
            text: i18n("Show the percentage on the sliders")
        }

        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: i18n("Sound") }

        QQC2.SpinBox {
            id: stepSpin
            Kirigami.FormData.label: i18n("Scroll step:")
            from: 1; to: 20
            textFromValue: (v) => i18n("%1 %", v)
            valueFromText: (t) => parseInt(t)
        }
        QQC2.SpinBox {
            id: maxSpin
            Kirigami.FormData.label: i18n("Maximum volume:")
            from: 100; to: 150; stepSize: 5
            textFromValue: (v) => i18n("%1 %", v)
            valueFromText: (t) => parseInt(t)
        }
        QQC2.Label {
            text: i18n("Above 100 % the sound server amplifies the signal and may distort.")
            opacity: 0.7
            visible: maxSpin.value > 100
            wrapMode: Text.WordWrap
            Layout.maximumWidth: Kirigami.Units.gridUnit * 22
        }
        QQC2.SpinBox {
            id: pollActiveSpin
            Kirigami.FormData.label: i18n("Refresh while open:")
            from: 500; to: 10000; stepSize: 250
            textFromValue: (v) => i18n("%1 ms", v)
            valueFromText: (t) => parseInt(t)
        }
        QQC2.SpinBox {
            id: pollIdleSpin
            Kirigami.FormData.label: i18n("Refresh while closed:")
            from: 2000; to: 60000; stepSize: 1000
            textFromValue: (v) => i18n("%1 ms", v)
            valueFromText: (t) => parseInt(t)
        }
        QQC2.Label {
            text: i18n("The background refresh is what powers the microphone-in-use dot on the panel icon.")
            opacity: 0.7
            wrapMode: Text.WordWrap
            Layout.maximumWidth: Kirigami.Units.gridUnit * 22
        }

        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: i18n("Brightness") }

        QQC2.SpinBox {
            id: minBrightSpin
            Kirigami.FormData.label: i18n("Lowest allowed level:")
            from: 1; to: 30
            textFromValue: (v) => i18n("%1 %", v)
            valueFromText: (t) => parseInt(t)
        }
        QQC2.SpinBox {
            id: brightStepSpin
            Kirigami.FormData.label: i18n("Scroll step:")
            from: 1; to: 20
            textFromValue: (v) => i18n("%1 %", v)
            valueFromText: (t) => parseInt(t)
        }
    }
}
