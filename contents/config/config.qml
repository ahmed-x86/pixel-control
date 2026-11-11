import QtQuick
import org.kde.plasma.configuration

ConfigModel {
    ConfigCategory {
        name: i18n("General")
        icon: "configure"
        source: "configGeneral.qml"
    }
    ConfigCategory {
        name: i18n("Layout")
        icon: "view-list-icons"
        source: "configLayout.qml"
    }
    ConfigCategory {
        name: i18n("Colours")
        icon: "color-management"
        source: "configColors.qml"
    }
    ConfigCategory {
        name: i18n("KDE Connect")
        icon: "kdeconnect"
        source: "configKdeConnect.qml"
    }
    ConfigCategory {
        name: i18n("Clock & header")
        icon: "clock"
        source: "configHeader.qml"
    }
    ConfigCategory {
        name: i18n("Sound & brightness")
        icon: "audio-volume-high"
        source: "configSound.qml"
    }
    ConfigCategory {
        name: i18n("Media player")
        icon: "multimedia-player"
        source: "configAppearance.qml"
    }
    ConfigCategory {
        name: i18n("Notifications")
        icon: "preferences-desktop-notification"
        source: "configNotifications.qml"
    }
    ConfigCategory {
        name: i18n("Tile options")
        icon: "preferences-desktop-theme"
        source: "configTiles.qml"
    }
    ConfigCategory {
        name: i18n("Buttons & power")
        icon: "system-shutdown"
        source: "configSession.qml"
    }
}
