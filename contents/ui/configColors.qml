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
                text: i18n("White on dark, black when active")
                onClicked: page.preset("#16161b", "#ffffff", "#000000", "#f2f2f7", "#2a2b33", "#2a2b33")
            }
            QQC2.Button {
                text: i18n("Black on light, white when active")
                onClicked: page.preset("#f4f4f8", "#111111", "#ffffff", "#1c1c22", "#e1e1e8", "#d4d4dc")
            }
            QQC2.Button {
                text: i18n("Blue accent")
                onClicked: page.preset("#101722", "#ffffff", "#ffffff", "#3d7bfd", "#1f2a3a", "#1f2a3a")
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
