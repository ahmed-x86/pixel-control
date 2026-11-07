import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM
import org.kde.kquickcontrols as KQuickControls

// Look of the big clock and the date under it: font, weight, colour ...
// (What the clock shows — 12/24 h, seconds, date format — stays on "Clock & header".)
KCM.SimpleKCM {
    id: page

    property string cfg_clockFont
    property alias cfg_clockWeight: clockWeightCombo.currentIndex
    property alias cfg_clockItalic: clockItalicCheck.checked
    property alias cfg_clockSpacing: clockSpacingSpin.value
    property alias cfg_clockColorMode: clockColorCombo.currentIndex
    property alias cfg_clockColor: clockColorBtn.color
    property alias cfg_clockOpacity: clockOpacitySlider.value

    property string cfg_dateFont
    property alias cfg_dateSize: dateSizeSpin.value
    property alias cfg_dateWeight: dateWeightCombo.currentIndex
    property alias cfg_dateItalic: dateItalicCheck.checked
    property alias cfg_dateSpacing: dateSpacingSpin.value
    property alias cfg_dateUppercase: dateUpperCheck.checked
    property alias cfg_dateColorMode: dateColorCombo.currentIndex
    property alias cfg_dateColor: dateColorBtn.color
    property alias cfg_dateOpacity: dateOpacitySlider.value
    property alias cfg_dateGap: dateGapSpin.value

    // Shown in the preview only: the real values come from "Clock & header".
    property int cfg_clockSize
    property string cfg_dateFormat

    // Popup colours (what the real popup uses), for the preview.
    property bool cfg_useCustomColors
    property color cfg_colorBackground
    property color cfg_colorText
    property color cfg_colorAccent

    property date now: new Date()
    Timer { interval: 10000; running: true; repeat: true; onTriggered: page.now = new Date() }

    readonly property color pvBackground: cfg_useCustomColors ? cfg_colorBackground : Kirigami.Theme.backgroundColor
    readonly property color pvText: cfg_useCustomColors ? cfg_colorText : Kirigami.Theme.textColor
    readonly property color pvAccent: cfg_useCustomColors ? cfg_colorAccent : Kirigami.Theme.highlightColor
    readonly property int pvClockSize: cfg_clockSize > 0 ? cfg_clockSize : 64

    function weightAt(i) { return weights[Math.max(0, Math.min(5, i))]; }
    function pickColor(mode, custom) {
        return mode === 1 ? pvAccent : (mode === 2 ? custom : pvText);
    }

    readonly property string defaultFamily: "Google Sans, Product Sans, sans-serif"
    readonly property var weights: [Font.Thin, Font.Light, Font.Normal, Font.Medium, Font.Bold, Font.Black]
    readonly property var weightNames: [i18n("Thin"), i18n("Light"), i18n("Regular"), i18n("Medium"), i18n("Bold"), i18n("Black")]
    readonly property var colorModes: [i18n("Theme text colour"), i18n("Accent colour"), i18n("Custom")]
    readonly property var fontList: [i18n("Default")].concat(Qt.fontFamilies())

    function resetStyle() {
        cfg_clockFont = "";
        clockWeightCombo.currentIndex = 2;
        clockItalicCheck.checked = false;
        clockSpacingSpin.value = 0;
        clockColorCombo.currentIndex = 0;
        clockOpacitySlider.value = 100;
        cfg_dateFont = "";
        dateSizeSpin.value = 15;
        dateWeightCombo.currentIndex = 3;
        dateItalicCheck.checked = false;
        dateSpacingSpin.value = 0;
        dateUpperCheck.checked = false;
        dateColorCombo.currentIndex = 0;
        dateOpacitySlider.value = 70;
        dateGapSpin.value = -8;
    }

    // Editable font list: pick a family, or type any font name / stack.
    component FontBox: QQC2.ComboBox {
        id: fb
        property string family: ""
        signal picked(string family)

        editable: true
        model: page.fontList
        implicitWidth: Kirigami.Units.gridUnit * 14

        function sync() {
            const i = family.length === 0 ? 0 : page.fontList.indexOf(family);
            if (i >= 0)
                currentIndex = i;
            else
                editText = family;
        }
        onFamilyChanged: sync()
        Component.onCompleted: sync()
        onActivated: idx => picked(idx === 0 ? "" : page.fontList[idx])
        onEditTextChanged: {
            if (activeFocus)
                picked(editText === page.fontList[0] ? "" : editText);
        }
    }

    Kirigami.FormLayout {
        // ------------------------------------------------------------ preview
        // Looks like the top of the popup and follows every change at once,
        // before you press Apply (it uses your popup colours too).
        Rectangle {
            id: preview
            Layout.preferredWidth: Kirigami.Units.gridUnit * 22
            Layout.preferredHeight: Math.max(130, previewCol.implicitHeight + 40)
            radius: 28
            clip: true
            color: page.pvBackground
            border.width: 1
            border.color: Qt.alpha(page.pvText, 0.18)

            Column {
                id: previewCol
                anchors.left: parent.left
                anchors.leftMargin: 22
                anchors.verticalCenter: parent.verticalCenter
                spacing: page.cfg_dateGap

                Text {
                    id: pvClock
                    text: Qt.formatTime(page.now, "h:mm AP")
                    font.pixelSize: page.pvClockSize
                    font.family: page.cfg_clockFont.length > 0 ? page.cfg_clockFont : page.defaultFamily
                    font.weight: page.weightAt(clockWeightCombo.currentIndex)
                    font.italic: clockItalicCheck.checked
                    font.letterSpacing: clockSpacingSpin.value
                    color: page.pickColor(clockColorCombo.currentIndex, clockColorBtn.color)
                    opacity: clockOpacitySlider.value / 100
                }
                Text {
                    id: pvDate
                    text: Qt.formatDate(page.now, page.cfg_dateFormat.length > 0 ? page.cfg_dateFormat : "dddd, d MMMM")
                    font.pixelSize: dateSizeSpin.value
                    font.family: page.cfg_dateFont.length > 0 ? page.cfg_dateFont : page.defaultFamily
                    font.weight: page.weightAt(dateWeightCombo.currentIndex)
                    font.italic: dateItalicCheck.checked
                    font.letterSpacing: dateSpacingSpin.value
                    font.capitalization: dateUpperCheck.checked ? Font.AllUppercase : Font.MixedCase
                    color: page.pickColor(dateColorCombo.currentIndex, dateColorBtn.color)
                    opacity: dateOpacitySlider.value / 100
                }
            }

            // a few status icons, like the real header
            Row {
                anchors.right: parent.right
                anchors.rightMargin: 20
                anchors.top: parent.top
                anchors.topMargin: 20
                spacing: 10
                Repeater {
                    model: ["network-wireless", "bluetooth-active", "audio-volume-high", "battery-080"]
                    delegate: Kirigami.Icon {
                        required property string modelData
                        width: 16; height: 16
                        source: modelData + "-symbolic"
                        isMask: true
                        color: page.pvText
                        opacity: 0.85
                    }
                }
            }
        }

        // ------------------------------------------------------------ clock
        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: i18n("Clock") }

        FontBox {
            Kirigami.FormData.label: i18n("Font:")
            family: page.cfg_clockFont
            onPicked: f => page.cfg_clockFont = f
        }
        QQC2.ComboBox {
            id: clockWeightCombo
            Kirigami.FormData.label: i18n("Weight:")
            model: page.weightNames
        }
        QQC2.CheckBox {
            id: clockItalicCheck
            text: i18n("Italic")
        }
        QQC2.SpinBox {
            id: clockSpacingSpin
            Kirigami.FormData.label: i18n("Letter spacing:")
            from: -8; to: 20
            textFromValue: (v) => i18n("%1 px", v)
            valueFromText: (t) => parseInt(t) || 0
        }
        QQC2.ComboBox {
            id: clockColorCombo
            Kirigami.FormData.label: i18n("Colour:")
            model: page.colorModes
        }
        KQuickControls.ColorButton {
            id: clockColorBtn
            Kirigami.FormData.label: i18n("Custom colour:")
            enabled: clockColorCombo.currentIndex === 2
        }
        RowLayout {
            Kirigami.FormData.label: i18n("Opacity:")
            QQC2.Slider {
                id: clockOpacitySlider
                from: 20; to: 100; stepSize: 5
                Layout.preferredWidth: Kirigami.Units.gridUnit * 10
            }
            QQC2.Label { text: i18n("%1 %", Math.round(clockOpacitySlider.value)) }
        }
        QQC2.Label {
            text: i18n("The clock size is on the “Clock & header” page.")
            opacity: 0.7
            wrapMode: Text.WordWrap
            Layout.maximumWidth: Kirigami.Units.gridUnit * 22
        }

        // ------------------------------------------------------------ date
        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: i18n("Date") }

        FontBox {
            Kirigami.FormData.label: i18n("Font:")
            family: page.cfg_dateFont
            onPicked: f => page.cfg_dateFont = f
        }
        QQC2.SpinBox {
            id: dateSizeSpin
            Kirigami.FormData.label: i18n("Size:")
            from: 9; to: 40
            textFromValue: (v) => i18n("%1 px", v)
            valueFromText: (t) => parseInt(t) || 15
        }
        QQC2.ComboBox {
            id: dateWeightCombo
            Kirigami.FormData.label: i18n("Weight:")
            model: page.weightNames
        }
        RowLayout {
            Kirigami.FormData.label: i18n("Style:")
            QQC2.CheckBox { id: dateItalicCheck; text: i18n("Italic") }
            QQC2.CheckBox { id: dateUpperCheck; text: i18n("CAPITALS") }
        }
        QQC2.SpinBox {
            id: dateSpacingSpin
            Kirigami.FormData.label: i18n("Letter spacing:")
            from: -4; to: 12
            textFromValue: (v) => i18n("%1 px", v)
            valueFromText: (t) => parseInt(t) || 0
        }
        QQC2.ComboBox {
            id: dateColorCombo
            Kirigami.FormData.label: i18n("Colour:")
            model: page.colorModes
        }
        KQuickControls.ColorButton {
            id: dateColorBtn
            Kirigami.FormData.label: i18n("Custom colour:")
            enabled: dateColorCombo.currentIndex === 2
        }
        RowLayout {
            Kirigami.FormData.label: i18n("Opacity:")
            QQC2.Slider {
                id: dateOpacitySlider
                from: 20; to: 100; stepSize: 5
                Layout.preferredWidth: Kirigami.Units.gridUnit * 10
            }
            QQC2.Label { text: i18n("%1 %", Math.round(dateOpacitySlider.value)) }
        }
        QQC2.SpinBox {
            id: dateGapSpin
            Kirigami.FormData.label: i18n("Gap below the clock:")
            from: -24; to: 24
            textFromValue: (v) => i18n("%1 px", v)
            valueFromText: (t) => parseInt(t) || 0
        }
        QQC2.Label {
            text: i18n("Whether the date is shown, and its format, are on the “Clock & header” page.")
            opacity: 0.7
            wrapMode: Text.WordWrap
            Layout.maximumWidth: Kirigami.Units.gridUnit * 22
        }

        QQC2.Button {
            Layout.topMargin: Kirigami.Units.largeSpacing
            icon.name: "edit-undo"
            text: i18n("Reset clock style")
            onClicked: page.resetStyle()
        }
    }
}
