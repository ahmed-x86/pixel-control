import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

// Full sound panel: speaker + microphone sliders, choose the default output /
// input device, and a mini mixer with one slider per playing app.
Item {
    id: root

    property var audio: null          // AudioBackend item
    property string mode: "all"       // all | output | input
    property int wheelStep: 5
    signal back()
    signal openSettings()

    readonly property int maxVol: audio ? audio.maxVolume : 100

    function sectionTitle(text) { return text; }

    ColumnLayout {
        anchors.fill: parent
        spacing: 12

        PanelHeader {
            title: root.mode === "output" ? i18n("Volume") : (root.mode === "input" ? i18n("Microphone") : i18n("Sound"))
            actionIcon: Qt.resolvedUrl("../icons/refresh.svg")
            actionToolTip: i18n("Refresh")
            onBack: root.back()
            onAction: if (root.audio) { root.audio.refresh(); root.audio.refreshDetails(); }
        }

        PixelLabel {
            Layout.fillWidth: true
            visible: !root.audio || !root.audio.available
            wrapMode: Text.WordWrap
            text: i18n("No sound server found. Install pulseaudio-utils (pactl) / pipewire-pulse.")
            color: Kirigami.Theme.textColor
            opacity: 0.7
        }

        Flickable {
            id: flick
            Layout.fillWidth: true
            Layout.fillHeight: true
            visible: root.audio && root.audio.available
            clip: true
            contentWidth: width
            contentHeight: col.implicitHeight
            boundsBehavior: Flickable.StopAtBounds
            QQC2.ScrollBar.vertical: QQC2.ScrollBar { policy: QQC2.ScrollBar.AsNeeded }

            ColumnLayout {
                id: col
                width: flick.width
                spacing: 10

                // ---------------- Output ----------------
                PixelLabel {
                    visible: root.mode !== "input"
                    text: i18n("Output")
                    font.pixelSize: 13
                    font.bold: true
                    opacity: 0.7
                    Layout.leftMargin: 8
                }
                VolumeSlider {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 56
                    visible: root.mode !== "input"
                    audio: root.audio
                    step: root.wheelStep
                }
                Repeater {
                    model: root.mode !== "input" && root.audio ? root.audio.sinks : []
                    delegate: ListRow {
                        required property var modelData
                        Layout.fillWidth: true
                        rowHeight: 52
                        iconSource: Qt.resolvedUrl("../icons/" + (/bluez|headphone|headset/i.test(modelData.name + modelData.description)
                                                                  ? "headphones" : "speaker") + ".svg")
                        title: modelData.description
                        highlighted: modelData.name === root.audio.sinkName
                        showCheck: highlighted
                        onClicked: root.audio.setDefaultSink(modelData.name)
                    }
                }

                // ---------------- Input ----------------
                PixelLabel {
                    visible: root.mode !== "output"
                    text: i18n("Input")
                    font.pixelSize: 13
                    font.bold: true
                    opacity: 0.7
                    Layout.leftMargin: 8
                    Layout.topMargin: 8
                }
                MicSlider {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 56
                    visible: root.mode !== "output"
                    audio: root.audio
                    step: root.wheelStep
                }
                Repeater {
                    model: root.mode !== "output" && root.audio ? root.audio.sources : []
                    delegate: ListRow {
                        required property var modelData
                        Layout.fillWidth: true
                        rowHeight: 52
                        iconSource: Qt.resolvedUrl("../icons/mic.svg")
                        title: modelData.description
                        highlighted: modelData.name === root.audio.sourceName
                        showCheck: highlighted
                        onClicked: root.audio.setDefaultSource(modelData.name)
                    }
                }

                // ---------------- Apps ----------------
                PixelLabel {
                    visible: root.mode !== "input"
                    text: i18n("Apps")
                    font.pixelSize: 13
                    font.bold: true
                    opacity: 0.7
                    Layout.leftMargin: 8
                    Layout.topMargin: 8
                }
                PixelLabel {
                    visible: root.mode !== "input" && (!root.audio || root.audio.playbackStreams.length === 0)
                    Layout.leftMargin: 8
                    text: i18n("No app is playing sound")
                    font.pixelSize: 14
                    opacity: 0.6
                }
                Repeater {
                    model: root.mode !== "input" && root.audio ? root.audio.playbackStreams : []
                    delegate: ColumnLayout {
                        required property var modelData
                        Layout.fillWidth: true
                        spacing: 2

                        RowLayout {
                            Layout.leftMargin: 8
                            spacing: 8
                            Kirigami.Icon {
                                source: modelData.icon || "applications-multimedia"
                                fallback: "applications-multimedia"
                                Layout.preferredWidth: 18
                                Layout.preferredHeight: 18
                            }
                            PixelLabel {
                                Layout.fillWidth: true
                                text: modelData.subtitle.length > 0 ? modelData.name + " — " + modelData.subtitle : modelData.name
                                font.pixelSize: 13
                                font.weight: Font.Medium
                                elide: Text.ElideRight
                            }
                        }
                        LevelSlider {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 40
                            value: modelData.volume / root.maxVol
                            displayScale: root.maxVol
                            wheelStep: root.wheelStep / root.maxVol
                            muted: modelData.muted
                            iconClickable: true
                            label: modelData.muted ? i18n("Unmute") : i18n("Mute")
                            iconSource: Qt.resolvedUrl("../icons/" + (modelData.muted ? "volume-off" : "volume-high") + ".svg")
                            onMoved: v => root.audio.setStreamVolume(modelData.id, v * root.maxVol)
                            onIconClicked: root.audio.toggleStreamMute(modelData.id)
                        }
                    }
                }
            }
        }

        PillButton {
            Layout.fillWidth: true
            Layout.preferredHeight: 52
            title: i18n("Sound settings")
            iconName: Qt.resolvedUrl("../icons/settings.svg")
            onClicked: root.openSettings()
        }
    }
}
