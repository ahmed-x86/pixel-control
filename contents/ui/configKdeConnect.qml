import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM
import "components"

// Nothing to configure about WHICH phone: the widget uses whichever phone is
// connected through KDE Connect right now, and says so when none is.
KCM.SimpleKCM {
    id: page

    property var cfg_kdeconnectSections
    property var cfg_kdeconnectSectionsDefault

    Registry { id: registry }

    Kirigami.FormLayout {
        QQC2.Label {
            Layout.maximumWidth: Kirigami.Units.gridUnit * 24
            wrapMode: Text.WordWrap
            text: i18n("The phone is detected automatically: whichever phone is connected through KDE Connect is used. When none is connected, the widget says “Not connected to any device right now.”")
            opacity: 0.8
        }

        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: i18n("Blocks on the KDE Connect page") }

        OrderEditor {
            Layout.fillWidth: true
            catalog: registry.kdeSections
            value: page.cfg_kdeconnectSections
            defaultValue: page.cfg_kdeconnectSectionsDefault
            hint: i18n("Choose what the page shows and in which order. The phone volume slider can also be put on the main page (Layout → Sliders) or inside a tile (Layout → Tiles → KDE Connect).")
            onValueEdited: list => page.cfg_kdeconnectSections = list
        }
    }
}
