import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM
import "components"

// Choose what is shown and in which order: whole sections, sliders, tiles,
// the bottom bar and the header status icons.
KCM.SimpleKCM {
    id: page

    property var cfg_sectionOrder
    property var cfg_sectionOrderDefault
    property var cfg_sliderOrder
    property var cfg_sliderOrderDefault
    property var cfg_tileOrder
    property var cfg_tileOrderDefault
    property var cfg_bottomOrder
    property var cfg_bottomOrderDefault
    property var cfg_headerIcons
    property var cfg_headerIconsDefault
    property var cfg_wideTiles
    property var cfg_wideTilesDefault
    property var cfg_controlsSliders
    property var cfg_controlsSlidersDefault

    Registry { id: registry }

    Kirigami.FormLayout {
        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: i18n("Sections of the popup (top to bottom)") }
        OrderEditor {
            Layout.fillWidth: true
            catalog: registry.sections
            value: page.cfg_sectionOrder
            defaultValue: page.cfg_sectionOrderDefault
            hint: i18n("Remove a section to hide it completely. The bottom bar is not in this list: it always stays pinned at the bottom, even when the content is long and scrolls.")
            onValueEdited: list => page.cfg_sectionOrder = list
        }

        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: i18n("Sliders on the main page") }
        OrderEditor {
            Layout.fillWidth: true
            catalog: registry.sliders
            value: page.cfg_sliderOrder
            defaultValue: page.cfg_sliderOrderDefault
            onValueEdited: list => page.cfg_sliderOrder = list
        }

        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: i18n("Tiles") }
        OrderEditor {
            Layout.fillWidth: true
            catalog: registry.tiles
            value: page.cfg_tileOrder
            defaultValue: page.cfg_tileOrderDefault
            shapeEnabled: true
            wideValue: page.cfg_wideTiles
            wideDefault: page.cfg_wideTilesDefault
            hint: i18n("Every tile can be Round or Wide. The grid has 4 columns: a wide tile uses two of them. Page tiles (Volume, Microphone, Sound, Brightness, All sliders, KDE Connect) open a page when tapped; right-click or press-and-hold gives a quick action (e.g. mute). So you can hide a slider from the main page and keep it behind a tile instead.")
            onValueEdited: list => page.cfg_tileOrder = list
            onWideEdited: list => page.cfg_wideTiles = list
        }

        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: i18n("Sliders on the “All sliders” page") }
        OrderEditor {
            Layout.fillWidth: true
            catalog: registry.sliders
            value: page.cfg_controlsSliders
            defaultValue: page.cfg_controlsSlidersDefault
            hint: i18n("Shown when you tap the “All sliders page” tile. A slider can be on the main page, on this page, or both.")
            onValueEdited: list => page.cfg_controlsSliders = list
        }

        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: i18n("Bottom bar") }
        OrderEditor {
            Layout.fillWidth: true
            catalog: registry.bottom
            value: page.cfg_bottomOrder
            defaultValue: page.cfg_bottomOrderDefault
            onValueEdited: list => page.cfg_bottomOrder = list
        }

        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: i18n("Status icons in the header") }
        OrderEditor {
            Layout.fillWidth: true
            catalog: registry.headerIcons
            value: page.cfg_headerIcons
            defaultValue: page.cfg_headerIconsDefault
            hint: i18n("An icon only appears while it has something to say (for example the microphone only while it is in use or muted).")
            onValueEdited: list => page.cfg_headerIcons = list
        }
    }
}
