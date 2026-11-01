import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    id: page

    // The alias must exactly match "cfg_" + the name in main.xml
    property alias cfg_mediaPlayerVisibility: visibilityCombo.currentIndex
    property alias cfg_mediaSkipMode: skipCombo.currentIndex
    property alias cfg_mediaSeekStep: seekSpin.value
    property alias cfg_mediaShowTime: timeCheck.checked
    property alias cfg_mediaArtOpacity: artSlider.value

    Kirigami.FormLayout {
        QQC2.ComboBox {
            id: visibilityCombo
            Kirigami.FormData.label: i18n("Show the player:")
            model: [
                i18n("Always"),
                i18n("Only while something is playing"),
                i18n("Never")
            ]
        }

        QQC2.ComboBox {
            id: skipCombo
            Kirigami.FormData.label: i18n("Side buttons:")
            model: [
                i18n("Previous / next track"),
                i18n("Seek backward / forward")
            ]
        }
        QQC2.SpinBox {
            id: seekSpin
            Kirigami.FormData.label: i18n("Seek step:")
            from: 1; to: 60
            textFromValue: (v) => i18n("%1 s", v)
            valueFromText: (t) => parseInt(t)
        }
        QQC2.Label {
            text: i18n("Also used when scrolling over the progress bar. Click the bar to jump to a position.")
            opacity: 0.7
            wrapMode: Text.WordWrap
            Layout.maximumWidth: Kirigami.Units.gridUnit * 22
        }
        QQC2.CheckBox {
            id: timeCheck
            text: i18n("Show elapsed / total time when hovering the progress bar")
        }

        RowLayout {
            Kirigami.FormData.label: i18n("Album art opacity:")
            QQC2.Slider {
                id: artSlider
                from: 0; to: 100; stepSize: 5
                Layout.preferredWidth: Kirigami.Units.gridUnit * 10
            }
            QQC2.Label { text: i18n("%1 %", Math.round(artSlider.value)) }
        }
    }
}
