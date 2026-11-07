import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM
import org.kde.kquickcontrols as KQuickControls

KCM.SimpleKCM {
    id: page

    property alias cfg_useCustomColors: customCheck.checked
    property alias cfg_colorBackground: bgBtn.color
    property alias cfg_colorText: textBtn.color
    property alias cfg_colorActiveText: activeTextBtn.color
    property alias cfg_colorAccent: accentBtn.color
    property alias cfg_colorTile: tileBtn.color
    property alias cfg_colorTrack: trackBtn.color
    property alias cfg_backgroundOpacity: opacitySlider.value

    property bool moreOpen: false

    // Ready-made palettes: name, background, text, text when active, accent, tile, track
    readonly property var morePresets: [
        // the three original presets
        { name: i18n("White on dark"),  bg: "#16161b", text: "#ffffff", act: "#000000", acc: "#f2f2f7", tile: "#2a2b33", track: "#2a2b33" },
        { name: i18n("Black on light"), bg: "#f4f4f8", text: "#111111", act: "#ffffff", acc: "#1c1c22", tile: "#e1e1e8", track: "#d4d4dc" },
        { name: i18n("Blue accent"),    bg: "#101722", text: "#ffffff", act: "#ffffff", acc: "#3d7bfd", tile: "#1f2a3a", track: "#1f2a3a" },
        // Catppuccin
        { name: "Catppuccin Latte",     bg: "#eff1f5", text: "#4c4f69", act: "#eff1f5", acc: "#8839ef", tile: "#ccd0da", track: "#bcc0cc" },
        { name: "Catppuccin Frappé",    bg: "#303446", text: "#c6d0f5", act: "#232634", acc: "#ca9ee6", tile: "#414559", track: "#51576d" },
        { name: "Catppuccin Macchiato", bg: "#24273a", text: "#cad3f5", act: "#181926", acc: "#c6a0f6", tile: "#363a4f", track: "#494d64" },
        { name: "Catppuccin Mocha",     bg: "#1e1e2e", text: "#cdd6f4", act: "#11111b", acc: "#cba6f7", tile: "#313244", track: "#45475a" },
        // PixelOS website: cream, butter yellow, mint, olive
        { name: i18n("Butter Cream"),   bg: "#fff7de", text: "#4a4637", act: "#1f1c10", acc: "#fde599", tile: "#f6ecc3", track: "#ece0ae" },
        { name: i18n("Mint Cream"),     bg: "#fff7de", text: "#4a4637", act: "#16301f", acc: "#b7e0c4", tile: "#f6ecc3", track: "#ece0ae" },
        { name: i18n("Olive Grove"),    bg: "#f7f0d2", text: "#3f3b2a", act: "#fff7de", acc: "#a79545", tile: "#ebe2b4", track: "#ddd29a" },
        // PixelOS banner: purple grid
        { name: i18n("Violet Grid"),    bg: "#46367f", text: "#ece6ff", act: "#2b2046", acc: "#d3c4fb", tile: "#5a4999", track: "#6a58aa" },
        { name: i18n("Violet Night"),   bg: "#2b2150", text: "#e6dcff", act: "#120d26", acc: "#9b82f0", tile: "#3d3270", track: "#4b3f84" },
        // Android 13 quick settings
        { name: i18n("Android 13"),     bg: "#0b141c", text: "#dfe3ea", act: "#0b1d33", acc: "#cfe5ff", tile: "#2a3138", track: "#3b434b" },
        // more
        { name: "Nord",                 bg: "#2e3440", text: "#eceff4", act: "#2e3440", acc: "#88c0d0", tile: "#3b4252", track: "#434c5e" },
        { name: "Dracula",              bg: "#282a36", text: "#f8f8f2", act: "#282a36", acc: "#bd93f9", tile: "#343746", track: "#44475a" },
        { name: "Gruvbox",              bg: "#282828", text: "#ebdbb2", act: "#282828", acc: "#fabd2f", tile: "#3c3836", track: "#504945" },
        { name: "Tokyo Night",          bg: "#1a1b26", text: "#c0caf5", act: "#16161e", acc: "#7aa2f7", tile: "#24283b", track: "#2f3549" },
        { name: i18n("Rosé"),           bg: "#191724", text: "#e0def4", act: "#191724", acc: "#ebbcba", tile: "#26233a", track: "#393552" },
        { name: i18n("Amoled Black"),   bg: "#000000", text: "#ffffff", act: "#000000", acc: "#ffffff", tile: "#1a1a1a", track: "#2a2a2a" },
        { name: i18n("Ocean Teal"),     bg: "#0b1b1f", text: "#d8f3f0", act: "#052a2a", acc: "#4fd1c5", tile: "#16302f", track: "#1f403f" },
        { name: i18n("Sunset"),         bg: "#1f1411", text: "#ffe9dd", act: "#2b1208", acc: "#ff9e6d", tile: "#33211b", track: "#44302a" },
        { name: i18n("Forest"),         bg: "#121a14", text: "#e2f0e0", act: "#0e2512", acc: "#8fd694", tile: "#1f2d22", track: "#2b3d2e" },
        { name: i18n("Sakura"),         bg: "#fdf2f5", text: "#4a2f3a", act: "#ffffff", acc: "#e8789b", tile: "#f4dde4", track: "#ebcdd6" }
    ]

    function preset(bg, text, activeText, accent, tile, track) {
        bgBtn.color = bg; textBtn.color = text; activeTextBtn.color = activeText;
        accentBtn.color = accent; tileBtn.color = tile; trackBtn.color = track;
        customCheck.checked = true;
    }

    Kirigami.FormLayout {
        QQC2.CheckBox {
            id: customCheck
            Kirigami.FormData.label: i18n("Colours:")
            text: i18n("Use my own colours (otherwise the system theme)")
        }

        Flow {
            Kirigami.FormData.label: i18n("Presets:")
            Layout.maximumWidth: Kirigami.Units.gridUnit * 24
            spacing: Kirigami.Units.smallSpacing
            QQC2.Button {
                text: page.moreOpen ? i18n("Hide presets") : i18n("More presets…")
                icon.name: page.moreOpen ? "arrow-up" : "arrow-down"
                onClicked: page.moreOpen = !page.moreOpen
            }
        }

        // All the extra palettes: click one to apply it.
        Flow {
            visible: page.moreOpen
            Layout.preferredWidth: Kirigami.Units.gridUnit * 24
            Layout.maximumWidth: Kirigami.Units.gridUnit * 24
            spacing: Kirigami.Units.smallSpacing

            Repeater {
                model: page.morePresets
                delegate: Rectangle {
                    id: card
                    required property var modelData
                    width: Kirigami.Units.gridUnit * 7.5
                    height: 64
                    radius: 14
                    color: modelData.bg
                    border.width: cardArea.containsMouse ? 2 : 1
                    border.color: cardArea.containsMouse ? modelData.acc
                                  : Qt.alpha(modelData.text, 0.25)

                    Column {
                        anchors.fill: parent
                        anchors.margins: 8
                        spacing: 6
                        Text {
                            width: parent.width
                            text: card.modelData.name
                            elide: Text.ElideRight
                            font.pixelSize: 12
                            font.bold: true
                            color: card.modelData.text
                        }
                        Row {
                            spacing: 5
                            Rectangle { width: 30; height: 18; radius: 9; color: card.modelData.acc }
                            Rectangle { width: 22; height: 18; radius: 9; color: card.modelData.tile }
                            Rectangle { width: 22; height: 18; radius: 9; color: card.modelData.track }
                            Rectangle { width: 18; height: 18; radius: 9; color: card.modelData.text }
                        }
                    }
                    MouseArea {
                        id: cardArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: page.preset(card.modelData.bg, card.modelData.text, card.modelData.act,
                                               card.modelData.acc, card.modelData.tile, card.modelData.track)
                    }
                }
            }
        }

        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: i18n("Colours") }

        KQuickControls.ColorButton {
            id: textBtn
            Kirigami.FormData.label: i18n("Icons and text:")
            enabled: customCheck.checked
        }
        KQuickControls.ColorButton {
            id: activeTextBtn
            Kirigami.FormData.label: i18n("Icons and text when active:")
            enabled: customCheck.checked
        }
        QQC2.Label {
            text: i18n("“Active” means an enabled tile, and any text or icon the slider progress is covering.")
            opacity: 0.7
            wrapMode: Text.WordWrap
            Layout.maximumWidth: Kirigami.Units.gridUnit * 22
        }
        KQuickControls.ColorButton {
            id: accentBtn
            Kirigami.FormData.label: i18n("Active tile / slider progress:")
            enabled: customCheck.checked
        }
        KQuickControls.ColorButton {
            id: tileBtn
            Kirigami.FormData.label: i18n("Inactive tiles and cards:")
            enabled: customCheck.checked
        }
        KQuickControls.ColorButton {
            id: trackBtn
            Kirigami.FormData.label: i18n("Slider track:")
            enabled: customCheck.checked
        }
        KQuickControls.ColorButton {
            id: bgBtn
            Kirigami.FormData.label: i18n("Popup background:")
            enabled: customCheck.checked
        }
        RowLayout {
            Kirigami.FormData.label: i18n("Background opacity:")
            QQC2.Slider {
                id: opacitySlider
                from: 30; to: 100; stepSize: 5
                Layout.preferredWidth: Kirigami.Units.gridUnit * 10
            }
            QQC2.Label { text: i18n("%1 %", Math.round(opacitySlider.value)) }
        }

        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: i18n("Preview") }

        // Small live preview built from the chosen colours.
        Rectangle {
            Layout.preferredWidth: Kirigami.Units.gridUnit * 20
            Layout.preferredHeight: 190
            id: pv
            radius: 24
            color: customCheck.checked ? bgBtn.color : Kirigami.Theme.backgroundColor

            readonly property color txt: customCheck.checked ? textBtn.color : Kirigami.Theme.textColor
            readonly property color actTxt: customCheck.checked ? activeTextBtn.color : Kirigami.Theme.highlightedTextColor
            readonly property color acc: customCheck.checked ? accentBtn.color : Kirigami.Theme.highlightColor
            readonly property color tile: customCheck.checked ? tileBtn.color : Kirigami.Theme.alternateBackgroundColor
            readonly property color track: customCheck.checked ? trackBtn.color : Kirigami.Theme.alternateBackgroundColor

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 16
                spacing: 12

                RowLayout {
                    spacing: 10
                    Repeater {
                        model: [ { t: "Wi-Fi", on: true }, { t: "Dark", on: false }, { t: "DND", on: false } ]
                        delegate: Rectangle {
                            required property var modelData
                            Layout.preferredWidth: 84
                            Layout.preferredHeight: 52
                            radius: 26
                            color: modelData.on ? pv.acc : pv.tile
                            Text {
                                anchors.centerIn: parent
                                text: modelData.t
                                font.pixelSize: 14
                                font.bold: true
                                color: modelData.on ? pv.actTxt : pv.txt
                            }
                        }
                    }
                }

                // slider at 55 %: left part is covered by the progress
                Rectangle {
                    id: sl
                    Layout.fillWidth: true
                    Layout.preferredHeight: 48
                    radius: 24
                    color: pv.track
                    clip: true

                    Text {
                        anchors.left: parent.left
                        anchors.leftMargin: 18
                        anchors.verticalCenter: parent.verticalCenter
                        text: i18n("Volume")
                        font.pixelSize: 14
                        color: pv.txt
                    }
                    Text {
                        anchors.right: parent.right
                        anchors.rightMargin: 18
                        anchors.verticalCenter: parent.verticalCenter
                        text: "55%"
                        font.pixelSize: 14
                        color: pv.txt
                    }
                    Rectangle {
                        width: parent.width * 0.55
                        height: parent.height
                        radius: 24
                        color: pv.acc
                        clip: true
                        Text {
                            anchors.left: parent.left
                            anchors.leftMargin: 18
                            anchors.verticalCenter: parent.verticalCenter
                            text: i18n("Volume")
                            font.pixelSize: 14
                            color: pv.actTxt
                        }
                    }
                }
            }
        }
    }
}
