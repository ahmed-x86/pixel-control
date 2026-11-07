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
    property var cfg_round17Tiles
    property var cfg_round17TilesDefault
    property var cfg_wide17Tiles
    property var cfg_wide17TilesDefault
    property var cfg_wide17sTiles
    property var cfg_wide17sTilesDefault
    property var cfg_sliderStyles
    property var cfg_sliderStylesDefault
    property alias cfg_sliderStyle: sliderStyleCombo.currentIndex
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
        RowLayout {
            Layout.fillWidth: true
            Layout.maximumWidth: Kirigami.Units.gridUnit * 32
            QQC2.Label { text: i18n("Style for all sliders:") }
            QQC2.ComboBox {
                id: sliderStyleCombo
                model: [i18n("Classic"), i18n("Android 17")]
            }
        }
        OrderEditor {
            Layout.fillWidth: true
            catalog: registry.sliders
            value: page.cfg_sliderOrder
            defaultValue: page.cfg_sliderOrderDefault
            sliderStyleEnabled: true
            styleValue: page.cfg_sliderStyles
            hint: i18n("The button next to each slider overrides the style for that slider only; “Default” follows the style chosen above.")
            onStylesEdited: list => page.cfg_sliderStyles = list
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
            round17Value: page.cfg_round17Tiles
            round17Default: page.cfg_round17TilesDefault
            wide17Value: page.cfg_wide17Tiles
            wide17Default: page.cfg_wide17TilesDefault
            wide17sValue: page.cfg_wide17sTiles
            wide17sDefault: page.cfg_wide17sTilesDefault
            hint: i18n("Every tile has 4 styles: Round, Wide, Round 17, Wide 17 and Wide 17 Soft (the last three are the Android 17 look, with the icon on its own chip). The grid has 4 columns: a wide tile uses two of them. Page tiles (Volume, Microphone, Sound, Brightness, All sliders, KDE Connect) open a page when tapped; right-click or press-and-hold gives a quick action (e.g. mute). So you can hide a slider from the main page and keep it behind a tile instead.")
            onValueEdited: list => page.cfg_tileOrder = list
            onShapesEdited: (wide, round17, wide17, wide17s) => {
                page.cfg_wideTiles = wide;
                page.cfg_round17Tiles = round17;
                page.cfg_wide17Tiles = wide17;
                page.cfg_wide17sTiles = wide17s;
            }
        }

        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: i18n("Sliders on the “All sliders” page") }
        OrderEditor {
            Layout.fillWidth: true
            catalog: registry.sliders
            value: page.cfg_controlsSliders
            defaultValue: page.cfg_controlsSlidersDefault
            sliderStyleEnabled: true
            styleValue: page.cfg_sliderStyles
            onStylesEdited: list => page.cfg_sliderStyles = list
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
