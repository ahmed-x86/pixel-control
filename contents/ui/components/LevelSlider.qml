import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

// The pill-shaped slider used for brightness, volume, microphone, phone ...
//  * drag / click anywhere on the track to set the level
//  * mouse wheel nudges it by `wheelStep`
//  * the icon is a real button (`iconClicked`, e.g. mute)
//  * optional chevron (`chevronClicked`, e.g. open the sound page)
//
// Colours (all come from Kirigami.Theme, which main.qml fills from the user's
// colour settings):
//   track            -> Theme.activeBackgroundColor
//   progress         -> Theme.highlightColor
//   icon / text      -> Theme.textColor
//   icon / text that the progress is covering -> Theme.highlightedTextColor
// The covered part is drawn by a second copy of the content, clipped to the
// progress, so a label that is half-covered is half-coloured, pixel exact.
Item {
    id: root

    property real value: 0                 // 0..1 of the track
    property real displayScale: 100        // value * displayScale is what the % label shows
    property real wheelStep: 0.05
    property bool muted: false
    property bool showPercent: true
    property bool showChevron: false
    property bool iconClickable: false
    property bool warn: false              // tint the progress (e.g. mic in use)
    property string iconSource: ""
    property string label: ""
    property string subtitle: ""
    property string valueText: ""          // overrides the "NN%" label when set
    readonly property bool dragging: area.pressed

    signal moved(real value)               // while dragging / scrolling
    signal released()
    signal iconClicked()
    signal chevronClicked()

    implicitWidth: 372
    implicitHeight: 56

    // Inner padding shared by ALL copies of the content (they must line up exactly).
    readonly property int contentLeft: 6
    readonly property int contentRight: 14

    property real pending: 0
    property real wheelAcc: 0
    readonly property real shown: dragging ? pending : value

    readonly property color fillColor: muted
        ? Kirigami.ColorUtils.tintWithAlpha(Kirigami.Theme.backgroundColor, Kirigami.Theme.textColor, 0.30)
        : (warn ? Kirigami.Theme.neutralTextColor : Kirigami.Theme.highlightColor)
    // On a muted (grey) progress the normal text colour stays readable.
    readonly property color coveredColor: muted ? Kirigami.Theme.textColor : Kirigami.Theme.highlightedTextColor

    opacity: enabled ? 1 : 0.5

    Accessible.role: Accessible.Slider
    Accessible.name: label
    Accessible.description: Math.round(shown * displayScale) + "%"

    // One layout, drawn up to three times (normal / covered / click targets).
    component SliderContent: RowLayout {
        id: content
        property Item owner
        property color fg: Kirigami.Theme.textColor
        property bool interactive: false

        spacing: 6

        Item {
            Layout.preferredWidth: 44
            Layout.fillHeight: true

            PixelIcon {
                anchors.centerIn: parent
                // The click-target copy must not draw anything: with a transparent
                // colour Kirigami.Icon falls back to its default (white) colour and
                // paints a second icon on top of the real one.
                visible: !content.interactive
                source: content.owner.iconSource
                size: 24
                color: content.fg
            }
            MouseArea {
                anchors.fill: parent
                enabled: content.interactive && content.owner.iconClickable
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: content.owner.iconClicked()
                QQC2.ToolTip.visible: containsMouse && content.owner.label.length > 0
                QQC2.ToolTip.text: content.owner.label
                QQC2.ToolTip.delay: Kirigami.Units.toolTipDelay
            }
        }

        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true
            PixelLabel {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width
                visible: content.owner.subtitle.length > 0
                text: content.owner.subtitle
                font.pixelSize: 12
                elide: Text.ElideRight
                opacity: 0.85
                color: content.fg
            }
        }

        PixelLabel {
            visible: content.owner.showPercent || content.owner.valueText.length > 0
            text: content.owner.valueText.length > 0
                  ? content.owner.valueText
                  : Math.round(content.owner.shown * content.owner.displayScale) + "%"
            font.pixelSize: 13
            font.weight: Font.Medium
            color: content.fg
            opacity: 0.9
        }

        Item {
            visible: content.owner.showChevron
            Layout.preferredWidth: 32
            Layout.fillHeight: true
            PixelIcon {
                anchors.centerIn: parent
                visible: !content.interactive
                source: Qt.resolvedUrl("../icons/chevron-right.svg")
                size: 20
                color: content.fg
                opacity: 0.85
            }
            MouseArea {
                anchors.fill: parent
                enabled: content.interactive
                cursorShape: Qt.PointingHandCursor
                onClicked: content.owner.chevronClicked()
            }
        }
    }

    Rectangle {
        id: track
        anchors.fill: parent
        radius: height / 2
        color: Kirigami.Theme.activeBackgroundColor
        clip: true

        // Drag surface.
        MouseArea {
            id: area
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            preventStealing: true

            function apply(x) {
                if (width <= 0)
                    return;
                root.pending = Math.max(0, Math.min(1, x / width));
                root.moved(root.pending);
            }
            onPressed: mouse => apply(mouse.x)
            onPositionChanged: mouse => { if (pressed) apply(mouse.x); }
            onReleased: root.released()
            onWheel: wheel => {
                const dy = wheel.angleDelta.y;
                wheel.accepted = true;
                if (dy === 0)
                    return;                       // axis-stop / empty events must not move the slider
                root.wheelAcc += dy;
                const steps = Math.trunc(root.wheelAcc / 120);   // 120 = one mouse-wheel notch
                if (steps === 0)
                    return;
                root.wheelAcc -= steps * 120;
                root.pending = Math.max(0, Math.min(1, root.value + steps * root.wheelStep));
                root.moved(root.pending);
                root.released();
            }
        }

        // 1) content in the normal colour (visible where the progress is not)
        SliderContent {
            x: root.contentLeft
            width: track.width - root.contentLeft - root.contentRight
            height: track.height
            owner: root
            fg: Kirigami.Theme.textColor
        }

        // 2) the progress
        Rectangle {
            id: fill
            height: parent.height
            width: Math.max(height, parent.width * Math.max(0, Math.min(1, root.shown)))
            radius: height / 2
            color: root.fillColor
            clip: true
            Behavior on color { ColorAnimation { duration: 200 } }
            Behavior on width {
                enabled: !root.dragging
                NumberAnimation { duration: 120; easing.type: Easing.OutCubic }
            }

            // 3) same content in the "covered" colour, clipped to the progress
            SliderContent {
                x: root.contentLeft
                width: track.width - root.contentLeft - root.contentRight
                height: track.height
                owner: root
                fg: root.coveredColor
            }
        }

        // 4) invisible copy on top that owns the click targets (icon, chevron)
        SliderContent {
            x: root.contentLeft
            width: track.width - root.contentLeft - root.contentRight
            height: track.height
            owner: root
            fg: "transparent"
            interactive: true
        }
    }
}
