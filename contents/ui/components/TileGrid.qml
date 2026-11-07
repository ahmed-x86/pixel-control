import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

// Builds the quick-settings grid from the user's ordered list of tile ids.
//
// Each tile is described ONCE by a "spec" (title, icon, state, what a click
// does ...). The grid then draws that spec either as a round tile or as a wide
// pill, depending on the shape the user picked, so every tile can be either.
//
// To add a tile: add it to Registry.qml and add a spec below + a case in specFor().
GridLayout {
    id: grid

    required property var ctrl            // main.qml root (state + actions)
    required property var registry
    property var order: []
    property var wideIds: []              // ids shown as a wide pill (classic)
    property var round17Ids: []           // ids shown round, Android 17 style
    property var wide17Ids: []            // ids shown wide, Android 17 style
    property var wide17sIds: []           // ids shown wide, Android 17 "soft" style
                                          // (everything else: classic round)
    property bool hideUnavailable: true
    property bool showLabels: false
    property int tileSize: 72
    readonly property int labelHeight: 22

    columns: 4
    rowSpacing: 16
    columnSpacing: 16
    uniformCellWidths: true

    // What every spec provides.
    component TileSpec: Item {
        visible: false
        property string title: ""
        property string subtitle: ""
        property string iconName: ""
        property bool active: false
        property bool busy: false
        property bool available: true
        property bool enabledTile: true
        property bool showChevron: false        // arrow on the wide shape
        signal primary()                        // click / tap
        signal secondary()                      // right-click / press-and-hold
        property bool hasChevronAction: false   // false: the arrow does the same as a click
        signal chevron()                        // tap on the arrow (only if hasChevronAction)
    }

    function specFor(id) {
        switch (id) {
        case "internet":     return internetS;
        case "bluetooth":    return bluetoothS;
        case "volume":       return volumeS;
        case "mic":          return micS;
        case "sound":        return soundS;
        case "brightness":   return brightnessS;
        case "controls":     return controlsS;
        case "kdeconnect":   return kdeS;
        case "powermode":    return powermodeS;
        case "dnd":          return dndS;
        case "nightlight":   return nightlightS;
        case "airplane":     return airplaneS;
        case "darkmode":     return darkmodeS;
        case "screenshot":   return screenshotS;
        case "screenrecord": return screenrecordS;
        case "caffeine":     return caffeineS;
        case "lock":         return lockS;
        case "volumemute":   return volumemuteS;
        case "micmute":      return micmuteS;
        case "custom1":      return custom1S;
        case "custom2":      return custom2S;
        case "customize":    return customizeS;
        }
        return null;
    }

    Repeater {
        model: grid.order

        delegate: Item {
            id: slot
            required property string modelData

            readonly property var def: grid.registry.find(grid.registry.tiles, modelData)
            readonly property bool soft: grid.wide17sIds.indexOf(modelData) >= 0
            readonly property bool style17: soft
                                            || grid.round17Ids.indexOf(modelData) >= 0
                                            || grid.wide17Ids.indexOf(modelData) >= 0
            readonly property bool wide: soft
                                         || grid.wide17Ids.indexOf(modelData) >= 0
                                         || (!style17 && grid.wideIds.indexOf(modelData) >= 0)
            readonly property var spec: specLoader.item

            Layout.fillWidth: true
            Layout.columnSpan: wide ? 2 : 1
            Layout.preferredWidth: 1
            Layout.preferredHeight: grid.tileSize + (grid.showLabels ? grid.labelHeight : 0)
            implicitHeight: Layout.preferredHeight

            visible: def !== null && spec !== null && (!grid.hideUnavailable || spec.available)

            Loader {
                id: specLoader
                sourceComponent: grid.specFor(slot.modelData)
            }

            Loader {
                anchors.fill: parent
                active: slot.spec !== null && slot.spec !== undefined
                sourceComponent: slot.wide ? pillView : roundView
            }

            Component {
                id: roundView
                GridButton {
                    label: slot.spec.title
                    subtitle: slot.spec.subtitle
                    iconName: slot.spec.iconName
                    isActive: slot.spec.active
                    busy: slot.spec.busy
                    enabled: slot.spec.enabledTile
                    showLabel: grid.showLabels
                    style17: slot.style17
                    onClicked: slot.spec.primary()
                    onRightClicked: slot.spec.secondary()
                }
            }
            Component {
                id: pillView
                Item {
                    PillButton {
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.top
                        height: grid.tileSize
                        title: slot.spec.title
                        subtitle: slot.spec.subtitle
                        iconName: slot.spec.iconName
                        isActive: slot.spec.active
                        busy: slot.spec.busy
                        enabled: slot.spec.enabledTile
                        showChevron: slot.spec.showChevron
                        style17: slot.style17
                        soft: slot.soft
                        onClicked: slot.spec.primary()
                        onChevronClicked: { if (slot.spec.hasChevronAction) slot.spec.chevron(); else slot.spec.primary(); }
                        onRightClicked: slot.spec.secondary()
                    }
                }
            }
        }
    }

    // ================================================================== connectivity
    Component {
        id: internetS
        TileSpec {
            title: i18n("Internet")
            subtitle: grid.ctrl.wifiSubtitle
            iconName: grid.registry.icon("wifi")
            active: grid.ctrl.wifiOn
            showChevron: true
            hasChevronAction: true
            onPrimary: grid.ctrl.setWifi(!grid.ctrl.wifiOn)
            onChevron: grid.ctrl.openPanel("wifi")
            onSecondary: grid.ctrl.openPanel("wifi")
        }
    }
    Component {
        id: bluetoothS
        TileSpec {
            title: i18n("Bluetooth")
            subtitle: grid.ctrl.bluetoothSubtitle
            iconName: grid.registry.icon("bluetooth")
            active: grid.ctrl.bluetoothOn
            showChevron: true
            hasChevronAction: true
            onPrimary: grid.ctrl.toggleBluetooth()
            onChevron: grid.ctrl.openPanel("bluetooth")
            onSecondary: grid.ctrl.openPanel("bluetooth")
        }
    }
    Component {
        id: airplaneS
        TileSpec {
            title: i18n("Airplane mode")
            subtitle: grid.ctrl.airplane.active ? i18n("On") : i18n("Off")
            iconName: grid.registry.icon("airplane")
            active: grid.ctrl.airplane.active
            onPrimary: grid.ctrl.airplane.toggle()
        }
    }
    Component {
        id: kdeS
        TileSpec {
            available: grid.ctrl.kde.cliAvailable
            title: grid.ctrl.kde.deviceName.length > 0 ? grid.ctrl.kde.deviceName : i18n("KDE Connect")
            subtitle: !grid.ctrl.kde.reachable ? i18n("Not connected")
                      : (grid.ctrl.kde.hasBattery ? i18n("%1%", grid.ctrl.kde.battery) + (grid.ctrl.kde.charging ? " ⚡" : "") : i18n("Connected"))
            iconName: grid.registry.icon("phone")
            active: grid.ctrl.kde.reachable
            showChevron: true
            onPrimary: grid.ctrl.openPanel("kdeconnect")
            onSecondary: grid.ctrl.kde.ping()
        }
    }

    // ================================================================== sound & brightness pages
    Component {
        id: volumeS
        TileSpec {
            available: grid.ctrl.audioAvailable
            title: i18n("Volume")
            subtitle: grid.ctrl.volumeMuted ? i18n("Muted") : i18n("%1%", grid.ctrl.volumePercent)
            iconName: grid.registry.icon(grid.ctrl.volumeMuted || grid.ctrl.volumePercent === 0 ? "volume-off"
                                         : (grid.ctrl.volumePercent < 40 ? "volume-low" : "volume-high"))
            active: grid.ctrl.volumeMuted
            showChevron: true
            onPrimary: grid.ctrl.openPanel("volume")
            onSecondary: grid.ctrl.audioItem.toggleMute()
        }
    }
    Component {
        id: micS
        TileSpec {
            available: grid.ctrl.audioAvailable
            title: i18n("Microphone")
            subtitle: grid.ctrl.micMuted ? i18n("Muted") : (grid.ctrl.micInUse ? i18n("In use") : i18n("%1%", grid.ctrl.micVolume))
            iconName: grid.registry.icon(grid.ctrl.micMuted ? "mic-off" : "mic")
            active: grid.ctrl.micMuted
            showChevron: true
            onPrimary: grid.ctrl.openPanel("mic")
            onSecondary: grid.ctrl.audioItem.toggleMicMute()
        }
    }
    Component {
        id: soundS
        TileSpec {
            available: grid.ctrl.audioAvailable
            title: i18n("Sound")
            subtitle: i18n("%1% · mic %2%", grid.ctrl.volumePercent, grid.ctrl.micVolume)
            iconName: grid.registry.icon(grid.ctrl.volumeMuted ? "volume-off" : "volume-high")
            active: grid.ctrl.volumeMuted || grid.ctrl.micMuted
            showChevron: true
            onPrimary: grid.ctrl.openPanel("sound")
            onSecondary: grid.ctrl.audioItem.toggleMute()
        }
    }
    Component {
        id: brightnessS
        TileSpec {
            title: i18n("Brightness")
            subtitle: grid.ctrl.nightLightOn ? i18n("Night Light on") : ""
            iconName: grid.registry.icon("brightness-high")
            showChevron: true
            onPrimary: grid.ctrl.openPanel("brightness")
            onSecondary: grid.ctrl.system.toggleNightLight()
        }
    }
    Component {
        id: controlsS
        TileSpec {
            title: i18n("Controls")
            subtitle: i18n("All sliders")
            iconName: grid.registry.icon("tune")
            showChevron: true
            onPrimary: grid.ctrl.openPanel("controls")
        }
    }

    // ================================================================== system
    Component {
        id: powermodeS
        TileSpec {
            available: grid.ctrl.profileAvailable
            enabledTile: grid.ctrl.profileAvailable && !grid.ctrl.profileBusy
            title: i18n("Power mode")
            subtitle: grid.ctrl.profileAvailable ? grid.ctrl.powerItem.profileLabel : i18n("Unavailable")
            iconName: grid.registry.icon("powermode")
            active: grid.ctrl.profileAvailable && grid.ctrl.profile !== "balanced"
            busy: grid.ctrl.profileBusy
            onPrimary: grid.ctrl.powerItem.cycleProfile()
        }
    }
    Component {
        id: dndS
        TileSpec {
            available: grid.ctrl.dndItem !== null
            enabledTile: grid.ctrl.dndItem !== null
            title: i18n("Do Not Disturb")
            subtitle: grid.ctrl.dndOn ? i18n("On") : i18n("Off")
            iconName: grid.registry.icon("dnd")
            active: grid.ctrl.dndOn
            onPrimary: grid.ctrl.dndItem.toggle()
        }
    }
    Component {
        id: nightlightS
        TileSpec {
            title: i18n("Night Light")
            subtitle: grid.ctrl.nightLightOn ? i18n("On") : i18n("Off")
            iconName: grid.registry.icon("nightlight")
            active: grid.ctrl.nightLightOn
            onPrimary: grid.ctrl.system.toggleNightLight()
            onSecondary: grid.ctrl.openPanel("brightness")
        }
    }
    Component {
        id: darkmodeS
        TileSpec {
            available: grid.ctrl.system.darkModeAvailable
            title: i18n("Dark mode")
            subtitle: grid.ctrl.darkModeOn ? i18n("On") : i18n("Off")
            iconName: grid.registry.icon("darkmode")
            active: grid.ctrl.darkModeOn
            onPrimary: grid.ctrl.system.toggleDarkMode()
        }
    }
    Component {
        id: caffeineS
        TileSpec {
            title: i18n("Keep awake")
            subtitle: grid.ctrl.caffeineOn ? i18n("On") : i18n("Off")
            iconName: grid.registry.icon("caffeine")
            active: grid.ctrl.caffeineOn
            onPrimary: grid.ctrl.system.toggleCaffeine()
        }
    }
    Component {
        id: lockS
        TileSpec {
            title: i18n("Lock screen")
            iconName: grid.registry.icon("lock")
            onPrimary: grid.ctrl.runSystem(() => grid.ctrl.system.lockScreen())
        }
    }
    Component {
        id: screenshotS
        TileSpec {
            title: i18n("Screenshot")
            iconName: grid.registry.icon("screenshot")
            onPrimary: grid.ctrl.runSystem(() => grid.ctrl.system.takeScreenshot(), true)
        }
    }
    Component {
        id: screenrecordS
        TileSpec {
            title: i18n("Screen record")
            subtitle: grid.ctrl.recording ? i18n("Recording — tap to stop") : i18n("Tap to start")
            iconName: grid.registry.icon("record")
            active: grid.ctrl.recording
            onPrimary: grid.ctrl.runSystem(() => grid.ctrl.system.toggleRecording(), !grid.ctrl.recording)
        }
    }

    // ================================================================== audio quick toggles
    Component {
        id: volumemuteS
        TileSpec {
            available: grid.ctrl.audioAvailable
            title: i18n("Mute speakers")
            subtitle: grid.ctrl.volumeMuted ? i18n("Muted") : i18n("%1%", grid.ctrl.volumePercent)
            iconName: grid.registry.icon(grid.ctrl.volumeMuted ? "volume-off" : "volume-high")
            active: grid.ctrl.volumeMuted
            onPrimary: grid.ctrl.audioItem.toggleMute()
            onSecondary: grid.ctrl.openPanel("volume")
        }
    }
    Component {
        id: micmuteS
        TileSpec {
            available: grid.ctrl.audioAvailable
            title: i18n("Mute microphone")
            subtitle: grid.ctrl.micMuted ? i18n("Muted") : (grid.ctrl.micInUse ? i18n("In use") : i18n("%1%", grid.ctrl.micVolume))
            iconName: grid.registry.icon(grid.ctrl.micMuted ? "mic-off" : "mic")
            active: grid.ctrl.micMuted
            onPrimary: grid.ctrl.audioItem.toggleMicMute()
            onSecondary: grid.ctrl.openPanel("mic")
        }
    }

    // ================================================================== custom
    Component {
        id: custom1S
        TileSpec {
            available: grid.ctrl.cfg.custom1Command.length > 0
            title: grid.ctrl.cfg.custom1Label.length > 0 ? grid.ctrl.cfg.custom1Label : i18n("Custom tile 1")
            subtitle: grid.ctrl.cfg.custom1Command
            iconName: grid.ctrl.cfg.custom1Icon.length > 0 ? grid.ctrl.cfg.custom1Icon : "system-run"
            onPrimary: grid.ctrl.runSystem(() => grid.ctrl.system.launch(grid.ctrl.cfg.custom1Command), true)
        }
    }
    Component {
        id: custom2S
        TileSpec {
            available: grid.ctrl.cfg.custom2Command.length > 0
            title: grid.ctrl.cfg.custom2Label.length > 0 ? grid.ctrl.cfg.custom2Label : i18n("Custom tile 2")
            subtitle: grid.ctrl.cfg.custom2Command
            iconName: grid.ctrl.cfg.custom2Icon.length > 0 ? grid.ctrl.cfg.custom2Icon : "system-run"
            onPrimary: grid.ctrl.runSystem(() => grid.ctrl.system.launch(grid.ctrl.cfg.custom2Command), true)
        }
    }
    Component {
        id: customizeS
        TileSpec {
            title: i18n("Edit tiles")
            iconName: grid.registry.icon("edit")
            onPrimary: grid.ctrl.openConfigure()
        }
    }
}
