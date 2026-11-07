import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM
import org.kde.kquickcontrols as KQuickControls

// Everything about the clock, the date and the header: what they show and how
// they look. A live preview is pinned at the bottom of the page, so it stays
// visible while you scroll and follows every change before you press Apply.
KCM.SimpleKCM {
    id: page

    // ---- what is shown
    property alias cfg_showSeconds: secondsCheck.checked
    property alias cfg_clockFormat: formatCombo.currentIndex
    property alias cfg_showDate: dateCheck.checked
    property string cfg_dateFormat
    property alias cfg_clockSize: sizeSpin.value
    property alias cfg_showBatteryPercent: batPctCheck.checked
    property alias cfg_batteryLowThreshold: lowSpin.value

    // ---- how the clock looks
    property string cfg_clockFont
    property alias cfg_clockWeight: clockWeightCombo.currentIndex
    property alias cfg_clockItalic: clockItalicCheck.checked
    property alias cfg_clockSpacing: clockSpacingSpin.value
    property alias cfg_clockColorMode: clockColorCombo.currentIndex
    property alias cfg_clockColor: clockColorBtn.color
    property alias cfg_clockOpacity: clockOpacitySlider.value

    // ---- how the date looks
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

    // ---- popup colours (only read, for the preview)
    property bool cfg_useCustomColors
    property color cfg_colorBackground
    property color cfg_colorText
    property color cfg_colorAccent

    readonly property var dateFormats: ["dddd, d MMMM", "ddd d MMM", "d MMMM yyyy", "dddd, d MMMM yyyy", "yyyy-MM-dd", "dd/MM/yyyy"]
    readonly property string defaultFamily: "Google Sans, Product Sans, sans-serif"
    readonly property var weights: [100, 300, 400, 500, 700, 900]
    readonly property var weightNames: [i18n("Thin"), i18n("Light"), i18n("Regular"), i18n("Medium"), i18n("Bold"), i18n("Black")]
    readonly property var colorModes: [i18n("Theme text colour"), i18n("Accent colour"), i18n("Custom")]
    readonly property var fontList: [i18n("Default")].concat(Qt.fontFamilies())

    function syncDateCombo() {
        const i = dateFormats.indexOf(cfg_dateFormat);
        if (i >= 0)
            dateCombo.currentIndex = i;
        else
            dateCombo.editText = cfg_dateFormat;
    }
    onCfg_dateFormatChanged: syncDateCombo()
    Component.onCompleted: syncDateCombo()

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

    // ============================================================ live preview
    footer: Rectangle {
        id: footerBar
        implicitHeight: pv.height + 28
        color: Kirigami.Theme.backgroundColor

        Kirigami.Separator { anchors.top: parent.top; anchors.left: parent.left; anchors.right: parent.right }

        // Same structure as the preview on the Colours page (plain items + Text).
        Rectangle {
            id: pv
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.verticalCenter: parent.verticalCenter
            width: Math.min(parent.width - 32, Kirigami.Units.gridUnit * 24)
            height: Math.max(110, pvClock.height + (dateCheck.checked ? pvDate.height + dateGapSpin.value : 0) + 36)
            radius: 24
            color: page.cfg_useCustomColors ? page.cfg_colorBackground : Kirigami.Theme.backgroundColor
            border.width: 1
            border.color: Qt.rgba(pvText.r, pvText.g, pvText.b, 0.2)

            readonly property color txt: page.cfg_useCustomColors ? page.cfg_colorText : Kirigami.Theme.textColor
            readonly property color acc: page.cfg_useCustomColors ? page.cfg_colorAccent : Kirigami.Theme.highlightColor
            property color pvText: txt

            Text {
                id: pvClock
                anchors.left: parent.left
                anchors.leftMargin: 20
                anchors.top: parent.top
                anchors.topMargin: 14
                text: formatCombo.currentIndex === 2
                      ? (secondsCheck.checked ? "10:30:45 AM" : "10:30 AM")
                      : (secondsCheck.checked ? "10:30:45" : "10:30")
                font.pixelSize: sizeSpin.value
                font.family: page.cfg_clockFont.length > 0 ? page.cfg_clockFont : page.defaultFamily
                font.weight: page.weights[clockWeightCombo.currentIndex >= 0 ? clockWeightCombo.currentIndex : 2]
                font.italic: clockItalicCheck.checked
                font.letterSpacing: clockSpacingSpin.value
                color: clockColorCombo.currentIndex === 1 ? pv.acc
                       : (clockColorCombo.currentIndex === 2 ? clockColorBtn.color : pv.txt)
                opacity: clockOpacitySlider.value / 100
            }
            Text {
                id: pvDate
                visible: dateCheck.checked
                anchors.left: parent.left
                anchors.leftMargin: 20
                anchors.top: pvClock.bottom
                anchors.topMargin: dateGapSpin.value
                text: Qt.formatDate(new Date(2026, 10, 7), page.cfg_dateFormat.length > 0 ? page.cfg_dateFormat : "dddd, d MMMM")
                font.pixelSize: dateSizeSpin.value
                font.family: page.cfg_dateFont.length > 0 ? page.cfg_dateFont : page.defaultFamily
                font.weight: page.weights[dateWeightCombo.currentIndex >= 0 ? dateWeightCombo.currentIndex : 3]
                font.italic: dateItalicCheck.checked
                font.letterSpacing: dateSpacingSpin.value
                font.capitalization: dateUpperCheck.checked ? Font.AllUppercase : Font.MixedCase
                color: dateColorCombo.currentIndex === 1 ? pv.acc
                       : (dateColorCombo.currentIndex === 2 ? dateColorBtn.color : pv.txt)
                opacity: dateOpacitySlider.value / 100
            }
        }
    }

    Kirigami.FormLayout {
        // ------------------------------------------------------------ clock
        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: i18n("Clock") }

        QQC2.ComboBox {
            id: formatCombo
            Kirigami.FormData.label: i18n("Time format:")
            model: [i18n("System default"), i18n("24-hour"), i18n("12-hour")]
        }
        QQC2.CheckBox {
            id: secondsCheck
            text: i18n("Show seconds")
        }
        QQC2.SpinBox {
            id: sizeSpin
            Kirigami.FormData.label: i18n("Clock size:")
            from: 32; to: 96; stepSize: 4
            textFromValue: (v) => i18n("%1 px", v)
            valueFromText: (t) => parseInt(t)
        }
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

        // ------------------------------------------------------------ date
        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: i18n("Date") }

        QQC2.CheckBox {
            id: dateCheck
            text: i18n("Show the date")
        }
        QQC2.ComboBox {
            id: dateCombo
            Kirigami.FormData.label: i18n("Date format:")
            enabled: dateCheck.checked
            editable: true
            model: page.dateFormats
            // Editable on purpose: any Qt date format string works.
            onEditTextChanged: if (activeFocus) page.cfg_dateFormat = editText
            onActivated: page.cfg_dateFormat = page.dateFormats[currentIndex]
        }
        QQC2.Label {
            text: i18n("Example: %1", Qt.formatDate(new Date(), page.cfg_dateFormat))
            opacity: 0.7
            visible: dateCheck.checked
        }
        FontBox {
            Kirigami.FormData.label: i18n("Font:")
            enabled: dateCheck.checked
            family: page.cfg_dateFont
            onPicked: f => page.cfg_dateFont = f
        }
        QQC2.SpinBox {
            id: dateSizeSpin
            Kirigami.FormData.label: i18n("Size:")
            enabled: dateCheck.checked
            from: 9; to: 40
            textFromValue: (v) => i18n("%1 px", v)
            valueFromText: (t) => parseInt(t) || 15
        }
        QQC2.ComboBox {
            id: dateWeightCombo
            Kirigami.FormData.label: i18n("Weight:")
            enabled: dateCheck.checked
            model: page.weightNames
        }
        RowLayout {
            Kirigami.FormData.label: i18n("Style:")
            enabled: dateCheck.checked
            QQC2.CheckBox { id: dateItalicCheck; text: i18n("Italic") }
            QQC2.CheckBox { id: dateUpperCheck; text: i18n("CAPITALS") }
        }
        QQC2.SpinBox {
            id: dateSpacingSpin
            Kirigami.FormData.label: i18n("Letter spacing:")
            enabled: dateCheck.checked
            from: -4; to: 12
            textFromValue: (v) => i18n("%1 px", v)
            valueFromText: (t) => parseInt(t) || 0
        }
        QQC2.ComboBox {
            id: dateColorCombo
            Kirigami.FormData.label: i18n("Colour:")
            enabled: dateCheck.checked
            model: page.colorModes
        }
        KQuickControls.ColorButton {
            id: dateColorBtn
            Kirigami.FormData.label: i18n("Custom colour:")
            enabled: dateCheck.checked && dateColorCombo.currentIndex === 2
        }
        RowLayout {
            Kirigami.FormData.label: i18n("Opacity:")
            enabled: dateCheck.checked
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
            enabled: dateCheck.checked
            from: -24; to: 24
            textFromValue: (v) => i18n("%1 px", v)
            valueFromText: (t) => parseInt(t) || 0
        }

        QQC2.Button {
            Layout.topMargin: Kirigami.Units.smallSpacing
            icon.name: "edit-undo"
            text: i18n("Reset clock and date style")
            onClicked: page.resetStyle()
        }

        // ------------------------------------------------------------ battery
        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: i18n("Battery") }

        QQC2.CheckBox {
            id: batPctCheck
            text: i18n("Show the percentage next to the battery")
        }
        QQC2.SpinBox {
            id: lowSpin
            Kirigami.FormData.label: i18n("Turn red below:")
            from: 5; to: 50; stepSize: 5
            textFromValue: (v) => i18n("%1 %", v)
            valueFromText: (t) => parseInt(t) || 0
        }
    }
}
