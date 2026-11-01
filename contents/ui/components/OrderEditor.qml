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

    signal valueEdited(var list)
    signal wideEdited(var list)

    function toggleWide(id) {
        const a = (wideValue || []).slice();
        const i = a.indexOf(id);
        if (i >= 0)
            a.splice(i, 1);
        else
            a.push(id);
        wideEdited(a);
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

    QQC2.Label {
        Layout.fillWidth: true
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
            visible: row.shown && ed.shapeEnabled
            readonly property bool isWide: row.info && (ed.wideValue || []).indexOf(row.info.id) >= 0
            text: isWide ? i18n("Wide") : i18n("Round")
            icon.name: isWide ? "view-split-left-right" : "media-record"
            onClicked: ed.toggleWide(row.info.id)
            QQC2.ToolTip.text: i18n("Switch between a round tile and a wide tile")
            QQC2.ToolTip.visible: hovered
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
            if (ed.shapeEnabled)
                ed.wideEdited(ed.wideDefault);
        }
    }
}
