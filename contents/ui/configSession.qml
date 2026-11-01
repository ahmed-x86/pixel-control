import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    id: page

    property alias cfg_settingsCommand: settingsField.text
    property alias cfg_powerAction: powerCombo.currentIndex
    property alias cfg_confirmSession: confirmCheck.checked

    Kirigami.FormLayout {
        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: i18n("Settings button") }

        QQC2.TextField {
            id: settingsField
            Kirigami.FormData.label: i18n("Command:")
            placeholderText: "systemsettings"
        }

        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: i18n("Power button") }

        QQC2.ComboBox {
            id: powerCombo
            Kirigami.FormData.label: i18n("Clicking it:")
            model: [i18n("Opens the power menu"), i18n("Opens the KDE logout screen")]
        }
        QQC2.CheckBox {
            id: confirmCheck
            Kirigami.FormData.label: i18n("Safety:")
            text: i18n("Ask for confirmation before shutdown, restart and log out")
        }
    }
}
