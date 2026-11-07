import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

// Clock + date on the left, live status icons on the right.
// Every status icon is real: it reflects actual state and (where it makes
// sense) is clickable. The microphone icon turns orange while any app is
// recording, like the privacy indicator on phones.
Item {
    id: root

    // ---- state (from main.qml) ----
    property bool wifiOn: false
    property bool bluetoothOn: false
    property bool batteryPresent: false
    property int batteryPercent: 0
    property bool batteryCharging: false
    property bool volumeMuted: false
    property int volumePercent: 0
    property bool audioAvailable: false
    property bool micMuted: false
    property bool micInUse: false
    property bool dndOn: false
    property bool caffeineOn: false
    property bool phoneReachable: false
    property int phoneBattery: -1
    property bool phoneCharging: false

    // ---- settings ----
    property var iconOrder: ["wifi", "bluetooth", "volume", "mic", "dnd", "caffeine", "battery"]
    property bool showSeconds: false
    property int clockFormat: 0              // 0 = system, 1 = 24h, 2 = 12h
    property bool showDate: true
    property string dateFormat: "dddd, d MMMM"
    property int clockSize: 64
    property bool showBatteryPercent: true
    property int batteryLow: 20

    // ---- clock / date look (Settings -> Clock style) ----
    property string clockFont: ""             // "" = the default Pixel font stack
    property int clockWeightIndex: 2          // index into weights below
    property bool clockItalic: false
    property real clockSpacing: 0
    property int clockColorMode: 0            // 0 text colour, 1 accent, 2 custom
    property color clockCustomColor: "#ffffff"
    property int clockOpacity: 100
    property string dateFont: ""
    property int dateSize: 15
    property int dateWeightIndex: 3
    property bool dateItalic: false
    property real dateSpacing: 0
    property bool dateUppercase: false
    property int dateColorMode: 0
    property color dateCustomColor: "#ffffff"
    property int dateOpacity: 70
    property int dateGap: -8

    readonly property var weights: [Font.Thin, Font.Light, Font.Normal, Font.Medium, Font.Bold, Font.Black]
    readonly property string defaultFamily: "Google Sans, Product Sans, sans-serif"
    function pickColor(mode, custom) {
        return mode === 1 ? Kirigami.Theme.highlightColor
             : (mode === 2 ? custom : Kirigami.Theme.textColor);
    }

    signal volumeClicked()
    signal micClicked()
    signal batteryClicked()

    property date now: new Date()

    readonly property string timeFormat: {
        let base;
        if (clockFormat === 1)
            base = showSeconds ? "HH:mm:ss" : "HH:mm";
        else if (clockFormat === 2)
            base = showSeconds ? "h:mm:ss AP" : "h:mm AP";
        else
            base = Qt.locale().timeFormat(showSeconds ? Locale.LongFormat : Locale.ShortFormat)
                       .replace(/\s*(t|tt|z|zzz)\b/g, "");   // drop the time-zone suffix
        return base;
    }

    implicitHeight: Math.max(clockContainer.height, statusRow.implicitHeight) + 4

    Timer {
        interval: root.showSeconds ? 1000 : 10000
        repeat: true
        running: root.visible
        triggeredOnStart: true
        onTriggered: root.now = new Date()
    }

    Item {
        id: clockContainer
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.topMargin: -12
        width: childrenRect.width
        height: childrenRect.height

        PixelLabel {
            id: timeText
            anchors.top: parent.top
            text: Qt.formatTime(root.now, root.timeFormat)
            font.pixelSize: root.clockSize
            font.family: root.clockFont.length > 0 ? root.clockFont : root.defaultFamily
            font.weight: root.weights[Math.max(0, Math.min(5, root.clockWeightIndex))]
            font.italic: root.clockItalic
            font.letterSpacing: root.clockSpacing
            color: root.pickColor(root.clockColorMode, root.clockCustomColor)
            opacity: root.clockOpacity / 100
            lineHeight: 0.8
        }

        PixelLabel {
            visible: root.showDate
            anchors.top: timeText.bottom
            anchors.topMargin: root.dateGap
            text: Qt.formatDate(root.now, root.dateFormat)
            font.pixelSize: root.dateSize
            font.family: root.dateFont.length > 0 ? root.dateFont : root.defaultFamily
            font.weight: root.weights[Math.max(0, Math.min(5, root.dateWeightIndex))]
            font.italic: root.dateItalic
            font.letterSpacing: root.dateSpacing
            font.capitalization: root.dateUppercase ? Font.AllUppercase : Font.MixedCase
            color: root.pickColor(root.dateColorMode, root.dateCustomColor)
            opacity: root.dateOpacity / 100
        }
    }

    RowLayout {
        id: statusRow
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.topMargin: 12
        spacing: 12

        Repeater {
            model: root.iconOrder

            delegate: Loader {
                id: slot
                required property string modelData
                Layout.alignment: Qt.AlignVCenter
                visible: item ? item.shown : false
                active: true
                sourceComponent: {
                    switch (modelData) {
                    case "wifi":      return wifiC;
                    case "bluetooth": return btC;
                    case "volume":    return volC;
                    case "mic":       return micC;
                    case "dnd":       return dndC;
                    case "caffeine":  return cafC;
                    case "phone":     return phoneC;
                    case "battery":   return batC;
                    }
                    return null;
                }
            }
        }
    }

    // ---- individual status icons ------------------------------------------------
    component StatusIcon: Item {
        id: si
        property string source
        property color tint: Kirigami.Theme.textColor
        property bool shown: true
        property bool clickable: false
        property string tip: ""
        property bool dot: false
        signal clicked()

        implicitWidth: 18
        implicitHeight: 18

        PixelIcon {
            anchors.fill: parent
            source: si.source
            size: 18
            color: si.tint
        }
        Rectangle {          // privacy dot
            visible: si.dot
            width: 7; height: 7; radius: 3.5
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.rightMargin: -2
            anchors.topMargin: -2
            color: Kirigami.Theme.neutralTextColor
        }
        MouseArea {
            id: ma
            anchors.fill: parent
            anchors.margins: -4
            enabled: si.clickable
            hoverEnabled: true
            cursorShape: si.clickable ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: si.clicked()
            QQC2.ToolTip.visible: containsMouse && si.tip.length > 0
            QQC2.ToolTip.text: si.tip
            QQC2.ToolTip.delay: Kirigami.Units.toolTipDelay
        }
    }

    Component {
        id: wifiC
        StatusIcon {
            source: Qt.resolvedUrl("../icons/wifi.svg")
            shown: root.wifiOn
            tip: i18n("Wi-Fi on")
        }
    }
    Component {
        id: btC
        StatusIcon {
            source: Qt.resolvedUrl("../icons/bluetooth.svg")
            shown: root.bluetoothOn
            tip: i18n("Bluetooth on")
        }
    }
    Component {
        id: volC
        StatusIcon {
            shown: root.audioAvailable
            clickable: true
            source: Qt.resolvedUrl("../icons/" + (root.volumeMuted || root.volumePercent === 0 ? "volume-off"
                                   : (root.volumePercent < 40 ? "volume-low" : "volume-high")) + ".svg")
            tint: root.volumeMuted ? Kirigami.Theme.disabledTextColor : Kirigami.Theme.textColor
            tip: root.volumeMuted ? i18n("Muted — click to unmute") : i18n("Volume %1% — click to mute", root.volumePercent)
            onClicked: root.volumeClicked()
        }
    }
    Component {
        id: micC
        StatusIcon {
            // Shown while an app records, or while the mic is muted.
            shown: root.audioAvailable && (root.micInUse || root.micMuted)
            clickable: true
            source: Qt.resolvedUrl("../icons/" + (root.micMuted ? "mic-off" : "mic") + ".svg")
            tint: root.micMuted ? Kirigami.Theme.disabledTextColor
                  : (root.micInUse ? Kirigami.Theme.neutralTextColor : Kirigami.Theme.textColor)
            dot: root.micInUse && !root.micMuted
            tip: root.micInUse ? i18n("An app is using the microphone") : i18n("Microphone muted")
            onClicked: root.micClicked()
        }
    }
    Component {
        id: dndC
        StatusIcon {
            source: Qt.resolvedUrl("../icons/dnd.svg")
            shown: root.dndOn
            tip: i18n("Do Not Disturb is on")
        }
    }
    Component {
        id: cafC
        StatusIcon {
            source: Qt.resolvedUrl("../icons/caffeine.svg")
            shown: root.caffeineOn
            tip: i18n("Keeping the system awake")
        }
    }
    Component {
        id: phoneC
        RowLayout {
            readonly property bool shown: root.phoneReachable && root.phoneBattery >= 0
            spacing: 4
            PixelIcon {
                source: Qt.resolvedUrl("../icons/phone.svg")
                size: 16
                color: Kirigami.Theme.textColor
                Layout.alignment: Qt.AlignVCenter
            }
            PixelLabel {
                text: i18n("%1%", root.phoneBattery) + (root.phoneCharging ? " ⚡" : "")
                font.pixelSize: 13
                font.weight: Font.Medium
                color: root.phoneBattery <= root.batteryLow && !root.phoneCharging
                       ? Kirigami.Theme.negativeTextColor : Kirigami.Theme.textColor
            }
        }
    }
    Component {
        id: batC
        RowLayout {
            id: bat
            readonly property bool shown: root.batteryPresent
            spacing: 6
            BatteryIcon {
                percent: root.batteryPercent
                charging: root.batteryCharging
                lowThreshold: root.batteryLow
                Layout.alignment: Qt.AlignVCenter
            }
            PixelLabel {
                visible: root.showBatteryPercent
                text: i18n("%1%", root.batteryPercent)
                font.pixelSize: 14
                font.weight: Font.Medium
                color: Kirigami.Theme.textColor
            }
        }
    }
}
