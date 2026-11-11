import QtQuick

// Single source of truth for everything the user can reorder / show / hide.
// Used by main.qml (to build the UI) and by the settings pages (to list the
// choices). Adding a tile = one entry here + one spec in TileGrid.qml.
QtObject {
    id: reg

    function icon(name) { return Qt.resolvedUrl("../icons/" + name + ".svg"); }

    // Every tile has 4 styles: round / wide (classic) and round17 / wide17
    // (Android 17 look). Chosen in Settings -> Layout (config keys wideTiles,
    // round17Tiles, wide17Tiles).
    readonly property var tiles: [
        { id: "internet",    label: i18n("Internet"),           icon: "wifi" },
        { id: "bluetooth",   label: i18n("Bluetooth"),          icon: "bluetooth" },
        { id: "volume",      label: i18n("Volume page"),        icon: "volume-high" },
        { id: "mic",         label: i18n("Microphone page"),    icon: "mic" },
        { id: "sound",       label: i18n("Sound page (volume + microphone)"), icon: "speaker" },
        { id: "brightness",  label: i18n("Brightness page"),    icon: "brightness-high" },
        { id: "controls",    label: i18n("All sliders page"),   icon: "tune" },
        { id: "kdeconnect",  label: i18n("KDE Connect"),        icon: "phone" },
        { id: "powermode",   label: i18n("Power mode"),         icon: "powermode" },
        { id: "dnd",         label: i18n("Do Not Disturb"),     icon: "dnd" },
        { id: "nightlight",  label: i18n("Night Light"),        icon: "nightlight" },
        { id: "airplane",    label: i18n("Airplane mode"),      icon: "airplane" },
        { id: "darkmode",    label: i18n("Dark mode"),          icon: "darkmode" },
        { id: "screenshot",  label: i18n("Screenshot"),         icon: "screenshot" },
        { id: "screenrecord",label: i18n("Screen record"),      icon: "record" },
        { id: "caffeine",    label: i18n("Keep awake"),         icon: "caffeine" },
        { id: "lock",        label: i18n("Lock screen"),        icon: "lock" },
        { id: "volumemute",  label: i18n("Mute speakers"),      icon: "volume-off" },
        { id: "micmute",     label: i18n("Mute microphone"),    icon: "mic-off" },
        { id: "custom1",     label: i18n("Custom tile 1"),      icon: "custom" },
        { id: "custom2",     label: i18n("Custom tile 2"),      icon: "custom" },
        { id: "customize",   label: i18n("Edit tiles"),         icon: "edit" }
    ]

    readonly property var sliders: [
        { id: "brightness",  label: i18n("Brightness"),          icon: "brightness-high" },
        { id: "volume",      label: i18n("Volume"),              icon: "volume-high" },
        { id: "mic",         label: i18n("Microphone"),          icon: "mic" },
        { id: "phonevolume", label: i18n("Phone volume (KDE Connect)"), icon: "phone" }
    ]

    readonly property var bottom: [
        { id: "tray",     label: i18n("System tray"), icon: "info" },
        { id: "settings", label: i18n("Settings"),    icon: "settings" },
        { id: "power",    label: i18n("Power"),       icon: "power" }
    ]

    // The bottom bar is always pinned to the bottom (it never scrolls away),
    // so it is not part of this list.
    readonly property var sections: [
        { id: "header",  label: i18n("Clock & status"), icon: "info" },
        { id: "sliders", label: i18n("Sliders"),        icon: "tune" },
        { id: "tiles",   label: i18n("Tiles"),          icon: "apps" },
        { id: "media",   label: i18n("Media player"),   icon: "media-playback-start" },
        { id: "notifications", label: i18n("Notifications"), icon: "dnd" }
    ]

    readonly property var headerIcons: [
        { id: "wifi",      label: i18n("Wi-Fi"),          icon: "wifi" },
        { id: "bluetooth", label: i18n("Bluetooth"),      icon: "bluetooth" },
        { id: "volume",    label: i18n("Volume"),         icon: "volume-high" },
        { id: "mic",       label: i18n("Microphone"),     icon: "mic" },
        { id: "dnd",       label: i18n("Do Not Disturb"), icon: "dnd" },
        { id: "caffeine",  label: i18n("Keep awake"),     icon: "caffeine" },
        { id: "phone",     label: i18n("Phone battery (KDE Connect)"), icon: "phone" },
        { id: "battery",   label: i18n("Battery"),        icon: "battery-full" }
    ]

    readonly property var kdeSections: [
        { id: "battery", label: i18n("Battery & network"),  icon: "battery-full" },
        { id: "volume",  label: i18n("Phone volume"),       icon: "volume-high" },
        { id: "media",   label: i18n("Phone media control"),icon: "media-playback-start" },
        { id: "actions", label: i18n("Actions (ring, send file ...)"), icon: "apps" }
    ]

    function find(list, id) {
        for (let i = 0; i < list.length; ++i)
            if (list[i].id === id)
                return list[i];
        return null;
    }
}
