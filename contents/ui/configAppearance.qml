import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

Kirigami.FormLayout {
    id: appearancePage

    // The alias must exactly match "cfg_" + the name in main.xml
    property alias cfg_mediaPlayerVisibility: mediaPlayerCombo.currentIndex

    QQC2.ComboBox {
        id: mediaPlayerCombo
        Kirigami.FormData.label: i18n("Media Player:")
        model: [
            i18n("Always show"),
            i18n("Show only when playing"),
            i18n("Never show")
        ]
    }
}