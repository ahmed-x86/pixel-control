import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    id: page

    property alias cfg_showSeconds: secondsCheck.checked
    property alias cfg_clockFormat: formatCombo.currentIndex
    property alias cfg_showDate: dateCheck.checked
    property string cfg_dateFormat
    property alias cfg_clockSize: sizeSpin.value
    property alias cfg_showBatteryPercent: batPctCheck.checked
    property alias cfg_batteryLowThreshold: lowSpin.value

    function syncDateCombo() {
        const i = dateFormats.indexOf(cfg_dateFormat);
        if (i >= 0)
            dateCombo.currentIndex = i;
        else
            dateCombo.editText = cfg_dateFormat;
    }
    onCfg_dateFormatChanged: syncDateCombo()
    Component.onCompleted: syncDateCombo()

    readonly property var dateFormats: ["dddd, d MMMM", "ddd d MMM", "d MMMM yyyy", "dddd, d MMMM yyyy", "yyyy-MM-dd", "dd/MM/yyyy"]

    Kirigami.FormLayout {
        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: i18n("Clock") }

        QQC2.ComboBox {
            id: formatCombo
            Kirigami.FormData.label: i18n("Time format:")
            model: [i18n("System default"), i18n("24-hour"), i18n("12-hour")]
        }
        QQC2.CheckBox {
            id: secondsCheck
            text: i18n("Show seconds")
        }
        QQC2.SpinBox {
            id: sizeSpin
            Kirigami.FormData.label: i18n("Clock size:")
            from: 32; to: 96; stepSize: 4
            textFromValue: (v) => i18n("%1 px", v)
            valueFromText: (t) => parseInt(t)
        }

        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: i18n("Date") }

        QQC2.CheckBox {
            id: dateCheck
            text: i18n("Show the date")
        }
        QQC2.ComboBox {
            id: dateCombo
            Kirigami.FormData.label: i18n("Date format:")
            enabled: dateCheck.checked
            editable: true
            model: page.dateFormats
            // Editable on purpose: any Qt date format string works.
            onEditTextChanged: if (activeFocus) page.cfg_dateFormat = editText
            onActivated: page.cfg_dateFormat = page.dateFormats[currentIndex]
        }
        QQC2.Label {
            text: i18n("Preview: %1", Qt.formatDate(new Date(), page.cfg_dateFormat))
            opacity: 0.7
            visible: dateCheck.checked
        }

        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: i18n("Battery") }

        QQC2.CheckBox {
            id: batPctCheck
            text: i18n("Show the percentage next to the battery")
        }
        QQC2.SpinBox {
            id: lowSpin
            Kirigami.FormData.label: i18n("Turn red below:")
            from: 5; to: 50; stepSize: 5
            textFromValue: (v) => i18n("%1 %", v)
            valueFromText: (t) => parseInt(t)
        }
    }
}
