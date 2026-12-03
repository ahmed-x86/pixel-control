import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    id: page

    // The alias must exactly match "cfg_" + the name in main.xml
    property alias cfg_notificationsMax: notifMaxSpin.value
    property alias cfg_notificationsShowBody: notifBodyCheck.checked
    property alias cfg_notificationsCompact: notifCompactCheck.checked
    property alias cfg_notificationsDismissAnim: notifDismissCombo.currentIndex
    property alias cfg_notificationsEmptyMode: notifEmptyCombo.currentIndex

    Kirigami.FormLayout {
        QQC2.SpinBox {
            id: notifMaxSpin
            Kirigami.FormData.label: i18n("Maximum shown:")
            from: 0; to: 50
            textFromValue: (v) => v === 0 ? i18n("Show all") : String(v)
            valueFromText: (t) => parseInt(t) || 0
        }

        QQC2.CheckBox {
            id: notifBodyCheck
            text: i18n("Show the message text of each notification")
        }

        QQC2.CheckBox {
            id: notifCompactCheck
            text: i18n("Compact notifications (title only, expand with an arrow)")
        }

        QQC2.Label {
            text: i18n("When enabled, each notification shows only its icon and title. A small arrow next to the title reveals the message and actions, and flips upward to collapse them again.")
            opacity: 0.7
            wrapMode: Text.WordWrap
            Layout.maximumWidth: Kirigami.Units.gridUnit * 22
        }

        QQC2.ComboBox {
            id: notifDismissCombo
            Kirigami.FormData.label: i18n("Dismiss animation:")
            model: [
                i18n("Slide to the right"),
                i18n("Slide to the left"),
                i18n("None (instant)")
            ]
        }

        QQC2.Label {
            text: i18n("Applies to the \u00d7 button, middle-click and \"Clear all\" (which slides all notifications out one after another).")
            opacity: 0.7
            wrapMode: Text.WordWrap
            Layout.maximumWidth: Kirigami.Units.gridUnit * 22
        }

        QQC2.ComboBox {
            id: notifEmptyCombo
            Kirigami.FormData.label: i18n("When no notifications:")
            model: [
                i18n("Card with background"),
                i18n("Without background (clean)"),
                i18n("Hidden completely")
            ]
        }

        QQC2.Label {
            text: i18n("Swipe a notification horizontally to dismiss it, or click the \u00d7 button or middle-click. Click a notification to open it.")
            opacity: 0.7
            wrapMode: Text.WordWrap
            Layout.maximumWidth: Kirigami.Units.gridUnit * 22
        }
    }
}
