import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

// "All sliders" page: whichever sliders you picked in Settings -> Layout.
Item {
    id: root

    property var sliderIds: []
    property var audio: null
    property var kde: null
    property int volumeStep: 5
    property int brightnessMin: 1
    property int brightnessStep: 5
    signal back()

    function captionFor(id) {
        switch (id) {
        case "brightness":  return i18n("Brightness");
        case "volume":      return i18n("Volume");
        case "mic":         return i18n("Microphone");
        case "phonevolume": return root.kde && root.kde.deviceName.length > 0 ? i18n("Phone: %1", root.kde.deviceName) : i18n("Phone volume");
        }
        return "";
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 12

        PanelHeader {
            title: i18n("Controls")
            onBack: root.back()
        }

        Flickable {
            id: flick
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            contentWidth: width
            contentHeight: col.implicitHeight
            boundsBehavior: Flickable.StopAtBounds
            QQC2.ScrollBar.vertical: QQC2.ScrollBar { policy: QQC2.ScrollBar.AsNeeded }

            ColumnLayout {
                id: col
                width: flick.width
                spacing: 6

                PixelLabel {
                    visible: root.sliderIds.length === 0
                    text: i18n("No sliders selected. Choose them in the widget settings (Layout).")
                    wrapMode: Text.WordWrap
                    Layout.fillWidth: true
                    opacity: 0.7
                }

                Repeater {
                    model: root.sliderIds
                    delegate: ColumnLayout {
                        id: row
                        required property string modelData
                        Layout.fillWidth: true
                        spacing: 4
                        visible: modelData !== "phonevolume" || (root.kde && root.kde.reachable)
                        Layout.bottomMargin: 10

                        PixelLabel {
                            Layout.leftMargin: 8
                            text: root.captionFor(row.modelData)
                            font.pixelSize: 13
                            font.bold: true
                            opacity: 0.7
                        }
                        Loader {
                            id: sl
                            Layout.fillWidth: true
                            Layout.preferredHeight: 56
                            sourceComponent: {
                                switch (row.modelData) {
                                case "brightness":  return brightnessC;
                                case "volume":      return volumeC;
                                case "mic":         return micC;
                                case "phonevolume": return phoneC;
                                }
                                return null;
                            }
                            onLoaded: {
                                sl.item.width = Qt.binding(() => sl.width);
                                sl.item.height = Qt.binding(() => sl.height);
                            }
                        }
                    }
                }
            }
        }
    }

    Component { id: brightnessC; BrightnessSlider { minPercent: root.brightnessMin; stepPercent: root.brightnessStep } }
    Component { id: volumeC;     VolumeSlider { audio: root.audio; step: root.volumeStep } }
    Component { id: micC;        MicSlider { audio: root.audio; step: root.volumeStep } }
    Component { id: phoneC;      PhoneVolumeSlider { kde: root.kde; step: root.volumeStep } }
}
