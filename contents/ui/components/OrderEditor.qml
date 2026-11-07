import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

// Settings widget: choose WHICH items are shown and in WHAT ORDER.
//   * top list    = shown, in display order (↑ ↓ to reorder, ✕ to remove)
//   * bottom list = available but hidden (+ to add)
// Works on a plain list of ids; the page stores it in a StringList setting.
ColumnLayout {
    id: ed

    property var catalog: []          // [{ id, label, icon, span? }]
    property var value: []            // current ordered ids
    property var defaultValue: []     // used by "Reset"
    property string hint: ""
    property bool allowEmpty: true

    // Optional per-item shape switch (round / wide) used by the tile list.
    property bool shapeEnabled: false
    property var wideValue: []
    property var wideDefault: []
    property var round17Value: []
    property var round17Default: []
    property var wide17Value: []
    property var wide17Default: []
    property var wide17sValue: []
    property var wide17sDefault: []

    // Optional per-item slider style (same as all / classic / Android 17).
    property bool sliderStyleEnabled: false
    property var styleValue: []          // entries "id:classic" / "id:17"
    signal stylesEdited(var list)

    function styleOf(id) {
        const pre = id + ":";
        const l = styleValue || [];
        for (let i = 0; i < l.length; ++i)
            if (l[i].indexOf(pre) === 0)
                return l[i].substring(pre.length);
        return "auto";
    }
    function styleLabel(s) {
        return s === "17" ? i18n("Android 17") : (s === "classic" ? i18n("Classic") : i18n("Default"));
    }
    function setStyle(id, s) {
        const l = (styleValue || []).filter(e => e.indexOf(id + ":") !== 0);
        if (s !== "auto")
            l.push(id + ":" + s);
        stylesEdited(l);
    }

    signal valueEdited(var list)
    signal shapesEdited(var wide, var round17, var wide17, var wide17s)

    // "round" | "wide" | "round17" | "wide17"
    function shapeOf(id) {
        if ((wide17sValue || []).indexOf(id) >= 0) return "wide17s";
        if ((wide17Value || []).indexOf(id) >= 0) return "wide17";
        if ((round17Value || []).indexOf(id) >= 0) return "round17";
        if ((wideValue || []).indexOf(id) >= 0) return "wide";
        return "round";
    }
    function shapeLabel(s) {
        switch (s) {
        case "wide":    return i18n("Wide");
        case "round17": return i18n("Round 17");
        case "wide17":  return i18n("Wide 17");
        case "wide17s": return i18n("Wide 17 Soft");
        }
        return i18n("Round");
    }
    function shapeIcon(s) {
        switch (s) {
        case "wide":    return "view-split-left-right";
        case "round17": return "media-record";
        case "wide17":  return "view-split-left-right";
        case "wide17s": return "view-split-left-right";
        }
        return "media-record";
    }
    function setShape(id, shape) {
        const strip = l => (l || []).filter(x => x !== id);
        const w = strip(wideValue), r = strip(round17Value), w17 = strip(wide17Value), w17s = strip(wide17sValue);
        if (shape === "wide") w.push(id);
        else if (shape === "round17") r.push(id);
        else if (shape === "wide17") w17.push(id);
        else if (shape === "wide17s") w17s.push(id);
        shapesEdited(w, r, w17, w17s);
    }

    function entry(id) {
        for (let i = 0; i < catalog.length; ++i)
            if (catalog[i].id === id)
                return catalog[i];
        return null;
    }
    // Drop ids that no longer exist (e.g. a tile removed in an update).
    readonly property var shownIds: (value || []).filter(id => entry(id) !== null)
    readonly property var hiddenEntries: catalog.filter(c => shownIds.indexOf(c.id) < 0)

    function move(i, delta) {
        const a = shownIds.slice();
        const j = i + delta;
        if (j < 0 || j >= a.length)
            return;
        const t = a[i]; a[i] = a[j]; a[j] = t;
        valueEdited(a);
    }
    function removeAt(i) {
        const a = shownIds.slice();
        a.splice(i, 1);
        if (a.length === 0 && !allowEmpty)
            return;
        valueEdited(a);
    }
    function add(id) {
        const a = shownIds.slice();
        a.push(id);
        valueEdited(a);
    }

    spacing: Kirigami.Units.smallSpacing

    // Never wider than this: otherwise the long hint text refuses to wrap, the
    // form grows past the window edge and the buttons on the right disappear.
    Layout.fillWidth: true
    Layout.maximumWidth: Kirigami.Units.gridUnit * 32
    Layout.preferredWidth: Kirigami.Units.gridUnit * 32

    QQC2.Label {
        Layout.fillWidth: true
        Layout.preferredWidth: 0
        visible: ed.hint.length > 0
        text: ed.hint
        wrapMode: Text.WordWrap
        opacity: 0.7
        font: Kirigami.Theme.smallFont
    }

    component ItemRow: RowLayout {
        id: row
        property var info
        property bool shown: true
        property int position: 0
        property int total: 0
        spacing: Kirigami.Units.smallSpacing

        Kirigami.Icon {
            source: row.info ? Qt.resolvedUrl("../icons/" + row.info.icon + ".svg") : ""
            isMask: true
            color: Kirigami.Theme.textColor
            implicitWidth: Kirigami.Units.iconSizes.smallMedium
            implicitHeight: Kirigami.Units.iconSizes.smallMedium
            opacity: row.shown ? 1 : 0.5
        }
        QQC2.Label {
            Layout.fillWidth: true
            text: row.info ? row.info.label : ""
            opacity: row.shown ? 1 : 0.6
            elide: Text.ElideRight
        }
        QQC2.Button {
            id: shapeBtn
            visible: row.shown && ed.shapeEnabled
            readonly property string shape: row.info ? ed.shapeOf(row.info.id) : "round"
            text: ed.shapeLabel(shape)
            icon.name: ed.shapeIcon(shape)
            onClicked: shapeMenu.popup(shapeBtn, 0, shapeBtn.height)
            QQC2.ToolTip.text: i18n("Choose the tile style")
            QQC2.ToolTip.visible: hovered

            QQC2.Menu {
                id: shapeMenu
                QQC2.MenuItem {
                    text: i18n("Round")
                    checkable: true
                    checked: shapeBtn.shape === "round"
                    onTriggered: ed.setShape(row.info.id, "round")
                }
                QQC2.MenuItem {
                    text: i18n("Wide")
                    checkable: true
                    checked: shapeBtn.shape === "wide"
                    onTriggered: ed.setShape(row.info.id, "wide")
                }
                QQC2.MenuItem {
                    text: i18n("Round 17  (Android 17 style)")
                    checkable: true
                    checked: shapeBtn.shape === "round17"
                    onTriggered: ed.setShape(row.info.id, "round17")
                }
                QQC2.MenuItem {
                    text: i18n("Wide 17  (Android 17 style)")
                    checkable: true
                    checked: shapeBtn.shape === "wide17"
                    onTriggered: ed.setShape(row.info.id, "wide17")
                }
                QQC2.MenuItem {
                    text: i18n("Wide 17 Soft  (Android 17, small subtle icon)")
                    checkable: true
                    checked: shapeBtn.shape === "wide17s"
                    onTriggered: ed.setShape(row.info.id, "wide17s")
                }
            }
        }
        QQC2.Button {
            id: styleBtn
            visible: row.shown && ed.sliderStyleEnabled
            readonly property string style: row.info ? ed.styleOf(row.info.id) : "auto"
            text: ed.styleLabel(style)
            icon.name: "games-config-board"
            onClicked: styleMenu.popup(styleBtn, 0, styleBtn.height)
            QQC2.ToolTip.text: i18n("Choose the slider style")
            QQC2.ToolTip.visible: hovered

            QQC2.Menu {
                id: styleMenu
                QQC2.MenuItem {
                    text: i18n("Default  (same as all sliders)")
                    checkable: true
                    checked: styleBtn.style === "auto"
                    onTriggered: ed.setStyle(row.info.id, "auto")
                }
                QQC2.MenuItem {
                    text: i18n("Classic")
                    checkable: true
                    checked: styleBtn.style === "classic"
                    onTriggered: ed.setStyle(row.info.id, "classic")
                }
                QQC2.MenuItem {
                    text: i18n("Android 17  (handle + gap)")
                    checkable: true
                    checked: styleBtn.style === "17"
                    onTriggered: ed.setStyle(row.info.id, "17")
                }
            }
        }
        QQC2.ToolButton {
            visible: row.shown
            icon.name: "go-up"
            enabled: row.position > 0
            onClicked: ed.move(row.position, -1)
            QQC2.ToolTip.text: i18n("Move up")
            QQC2.ToolTip.visible: hovered
        }
        QQC2.ToolButton {
            visible: row.shown
            icon.name: "go-down"
            enabled: row.position < row.total - 1
            onClicked: ed.move(row.position, 1)
            QQC2.ToolTip.text: i18n("Move down")
            QQC2.ToolTip.visible: hovered
        }
        QQC2.ToolButton {
            visible: row.shown
            icon.name: "list-remove"
            onClicked: ed.removeAt(row.position)
            QQC2.ToolTip.text: i18n("Remove")
            QQC2.ToolTip.visible: hovered
        }
        QQC2.ToolButton {
            visible: !row.shown
            icon.name: "list-add"
            onClicked: ed.add(row.info.id)
            QQC2.ToolTip.text: i18n("Add")
            QQC2.ToolTip.visible: hovered
        }
    }

    Repeater {
        model: ed.shownIds
        delegate: ItemRow {
            required property string modelData
            required property int index
            Layout.fillWidth: true
            info: ed.entry(modelData)
            position: index
            total: ed.shownIds.length
        }
    }

    QQC2.Label {
        visible: ed.shownIds.length === 0
        text: i18n("Nothing shown")
        opacity: 0.6
    }

    QQC2.Label {
        visible: ed.hiddenEntries.length > 0
        Layout.topMargin: Kirigami.Units.smallSpacing
        text: i18n("Available")
        font.bold: true
        opacity: 0.7
    }
    Repeater {
        model: ed.hiddenEntries
        delegate: ItemRow {
            required property var modelData
            Layout.fillWidth: true
            info: modelData
            shown: false
        }
    }

    QQC2.Button {
        Layout.topMargin: Kirigami.Units.smallSpacing
        icon.name: "edit-undo"
        text: i18n("Reset to default")
        onClicked: {
            ed.valueEdited(ed.defaultValue);
            if (ed.sliderStyleEnabled)
                ed.stylesEdited([]);
            if (ed.shapeEnabled)
                ed.shapesEdited(ed.wideDefault, ed.round17Default, ed.wide17Default, ed.wide17sDefault);
        }
    }
}
