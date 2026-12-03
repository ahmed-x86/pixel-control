import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.plasma.plasmoid
import org.kde.kirigami as Kirigami
import org.kde.notificationmanager as NotificationManager

// Notifications Component inspired by end-4 / dots-hyprland (Material You / M3 Expressive).
// Features:
//  * Standalone full-width cards matching MediaPlayerCard (no awkward outer container)
//  * Flat horizontal swipe-to-dismiss (no tilt/rotation) with velocity flick detection
//  * Refined, neutral close (×) button that turns red on hover
//  * Configurable dismiss animation for the × button and "Clear all": slide right / slide left / instant
//    ("Clear all" slides every card out with a short staggered cascade)
//  * Optional compact mode: title only + small chevron that expands/collapses the details
//  * Configurable empty state: with card background, without background, or completely hidden
//  * Low distance threshold (~48px or quick flick) for effortless dismiss
//  * Interactive "+ X more" pill button with pointing-hand cursor, hover effects & expand/collapse
//  * Smooth height collapse animation when dismissing
//  * Middle-click instant dismiss, normal click opens default action
//  * Action buttons support if provided by the notification
Item {
    id: root

    readonly property var cfg: Plasmoid.configuration
    property bool showAllExpanded: false
    readonly property int configuredMax: cfg.notificationsMax > 0 ? cfg.notificationsMax : 9999
    readonly property int currentLimit: showAllExpanded ? 9999 : configuredMax
    readonly property bool showBody: cfg.notificationsShowBody !== false
    readonly property bool compactMode: cfg.notificationsCompact === true
    // 0 = slide right, 1 = slide left, 2 = instant (no animation)
    readonly property int dismissMode: cfg.notificationsDismissAnim !== undefined ? cfg.notificationsDismissAnim : 0

    // Emitted by "Clear all" so every visible card can animate out
    signal clearAllRequested()
    readonly property int emptyMode: cfg.notificationsEmptyMode !== undefined ? cfg.notificationsEmptyMode : 0
    readonly property int total: notifs.count

    // Hide entire section if there are 0 notifications and user chose "Hidden completely" (emptyMode === 2)
    readonly property bool shouldShow: total > 0 || emptyMode !== 2

    implicitHeight: rootCol.implicitHeight
    height: implicitHeight

    NotificationManager.Notifications {
        id: notifs
        showExpired: true
        showDismissed: true
        showJobs: false
        limit: 50
        groupMode: NotificationManager.Notifications.GroupDisabled
        sortMode: NotificationManager.Notifications.SortByDate
        sortOrder: Qt.DescendingOrder
        urgencies: NotificationManager.Notifications.LowUrgency
                   | NotificationManager.Notifications.NormalUrgency
                   | NotificationManager.Notifications.CriticalUrgency
    }

    function dismiss(row) {
        if (row >= 0 && row < notifs.count) {
            notifs.close(notifs.index(row, 0));
        }
    }

    function open(row) {
        if (row >= 0 && row < notifs.count) {
            notifs.invokeDefaultAction(notifs.index(row, 0), NotificationManager.Notifications.Close);
        }
    }

    // Removes everything immediately (also used as a final sweep after the animation)
    function clearAllNow() {
        notifs.clear(NotificationManager.Notifications.ClearExpired);
        for (let i = notifs.count - 1; i >= 0; --i)
            notifs.close(notifs.index(i, 0));
    }

    function clearAll() {
        if (dismissMode === 2 || notifs.count === 0) {
            clearAllNow();
            return;
        }
        clearAllRequested();
        // Safety net: remove anything that did not animate (e.g. cards beyond the display limit)
        sweepTimer.restart();
    }

    Timer {
        id: sweepTimer
        interval: 950
        repeat: false
        onTriggered: root.clearAllNow()
    }

    function ago(date) {
        if (!date)
            return "";
        const d = new Date(date);
        const mins = Math.floor((Date.now() - d.getTime()) / 60000);
        if (mins < 1)
            return i18n("now");
        if (mins < 60)
            return i18n("%1 min", mins);
        if (mins < 1440)
            return i18n("%1 h", Math.floor(mins / 60));
        return Qt.formatDate(d, "d MMM");
    }

    // Periodic tick to update relative timestamps
    property int tick: 0
    Timer {
        interval: 30000
        running: root.visible
        repeat: true
        onTriggered: root.tick++
    }

    ColumnLayout {
        id: rootCol
        width: parent.width
        spacing: 10

        // ---------------- Section Header Row ----------------
        RowLayout {
            visible: root.total > 0 || root.emptyMode !== 2
            Layout.fillWidth: true
            Layout.leftMargin: 8
            Layout.rightMargin: 8
            spacing: 8

            PixelIcon {
                source: Qt.resolvedUrl("../icons/dnd.svg")
                size: 18
                color: Kirigami.Theme.textColor
                opacity: 0.85
            }

            PixelLabel {
                Layout.fillWidth: true
                text: root.total > 0 ? i18n("Notifications  ·  %1", root.total) : i18n("Notifications")
                font.pixelSize: 14
                font.bold: true
                elide: Text.ElideRight
            }

            // "Clear all" button (pill style)
            Rectangle {
                visible: root.total > 0
                implicitWidth: clearText.implicitWidth + 24
                implicitHeight: 28
                radius: 14
                color: clearMouse.pressed
                    ? Kirigami.ColorUtils.tintWithAlpha(Kirigami.Theme.alternateBackgroundColor, Kirigami.Theme.textColor, 0.22)
                    : (clearMouse.containsMouse
                        ? Kirigami.ColorUtils.tintWithAlpha(Kirigami.Theme.alternateBackgroundColor, Kirigami.Theme.textColor, 0.12)
                        : Kirigami.ColorUtils.tintWithAlpha(Kirigami.Theme.alternateBackgroundColor, Kirigami.Theme.textColor, 0.06))
                Behavior on color { ColorAnimation { duration: 120 } }

                PixelLabel {
                    id: clearText
                    anchors.centerIn: parent
                    text: i18n("Clear all")
                    font.pixelSize: 12
                    font.weight: Font.Medium
                    opacity: clearMouse.containsMouse ? 1.0 : 0.8
                }

                MouseArea {
                    id: clearMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.clearAll()
                }
            }
        }

        // ---------------- Empty State Card (Configurable) ----------------
        Item {
            visible: root.total === 0 && root.emptyMode !== 2
            Layout.fillWidth: true
            Layout.preferredHeight: 125

            // Card background only when emptyMode === 0 ("Card with background")
            Rectangle {
                anchors.fill: parent
                visible: root.emptyMode === 0
                radius: 28
                color: Kirigami.Theme.alternateBackgroundColor
                border.width: 1
                border.color: Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.05)
            }

            ColumnLayout {
                anchors.centerIn: parent
                spacing: 8

                PixelIcon {
                    Layout.alignment: Qt.AlignHCenter
                    source: Qt.resolvedUrl("../icons/notifications-empty.svg")
                    size: 42
                    color: Kirigami.Theme.textColor
                    opacity: 0.35
                }

                PixelLabel {
                    Layout.alignment: Qt.AlignHCenter
                    text: i18n("All caught up!")
                    font.pixelSize: 14
                    font.weight: Font.DemiBold
                    opacity: 0.85
                }

                PixelLabel {
                    Layout.alignment: Qt.AlignHCenter
                    text: i18n("No new notifications")
                    font.pixelSize: 12
                    opacity: 0.45
                }
            }
        }

        // ---------------- Notifications Cards List ----------------
        ColumnLayout {
            visible: root.total > 0
            Layout.fillWidth: true
            spacing: 10

            Repeater {
                model: notifs

                delegate: Item {
                    id: rowWrapper
                    required property int index
                    required property var model

                    readonly property bool inRange: rowWrapper.index < root.currentLimit
                    visible: inRange && height > 0
                    Layout.fillWidth: true

                    property bool isDismissing: false

                    // --- Compact mode state ---
                    property bool expanded: false
                    readonly property string bodyPlain: (rowWrapper.model.body || "").replace(/<[^>]*>/g, "")
                    readonly property var actionsList: {
                        try {
                            return rowWrapper.model && rowWrapper.model.actions ? rowWrapper.model.actions : [];
                        } catch (e) {
                            return [];
                        }
                    }
                    readonly property bool hasBody: root.showBody && bodyPlain.length > 0
                    readonly property bool hasActions: actionsList.length > 0
                    readonly property bool hasDetails: hasBody || hasActions
                    // Details (body + actions) are visible unless compact mode is on and the card is collapsed
                    readonly property bool showDetails: !root.compactMode || expanded
                    implicitHeight: isDismissing ? 0 : cardContainer.implicitHeight
                    height: implicitHeight
                    clip: true

                    Behavior on implicitHeight {
                        NumberAnimation { duration: 240; easing.type: Easing.InOutCubic }
                    }

                    // The draggable / swipable card
                    Item {
                        id: cardContainer
                        width: rowWrapper.width
                        implicitHeight: cardRect.implicitHeight

                        transform: Translate {
                            id: cardTranslate
                            x: 0
                        }

                        // Standalone Card Surface (Full Width, matching MediaPlayerCard)
                        Rectangle {
                            id: cardRect
                            width: parent.width
                            implicitHeight: cardInnerCol.implicitHeight + 24
                            radius: 28
                            color: dragArea.dragActive
                                ? Kirigami.ColorUtils.tintWithAlpha(Kirigami.Theme.alternateBackgroundColor, Kirigami.Theme.textColor, 0.12)
                                : (dragArea.containsMouse
                                    ? Kirigami.ColorUtils.tintWithAlpha(Kirigami.Theme.alternateBackgroundColor, Kirigami.Theme.textColor, 0.08)
                                    : Kirigami.Theme.alternateBackgroundColor)
                            border.width: 1
                            border.color: Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.06)

                            Behavior on color { ColorAnimation { duration: 150 } }

                            function flyOut(toRight) {
                                flyOutAnim.toX = toRight ? (rowWrapper.width + 60) : -(rowWrapper.width + 60);
                                flyOutAnim.start();
                            }

                            function snapBack() {
                                snapAnim.start();
                            }

                            // Used by the × button, middle-click and "Clear all"
                            function dismissDirectly() {
                                if (rowWrapper.isDismissing) return;
                                if (root.dismissMode === 2) {
                                    root.dismiss(rowWrapper.index);
                                    return;
                                }
                                flyOut(root.dismissMode === 0);
                            }

                            // Gesture & Drag handler (Flat horizontal swipe)
                            MouseArea {
                                id: dragArea
                                z: 1
                                anchors.fill: parent
                                hoverEnabled: true
                                acceptedButtons: Qt.LeftButton | Qt.MiddleButton
                                cursorShape: dragActive ? Qt.ClosedHandCursor : Qt.PointingHandCursor

                                property real startX: 0
                                property real startY: 0
                                property real lastX: 0
                                property real lastTime: 0
                                property real velocityX: 0
                                property bool dragActive: false

                                onPressed: mouse => {
                                    if (mouse.button === Qt.MiddleButton) {
                                        cardRect.dismissDirectly();
                                        return;
                                    }
                                    if (mouse.button === Qt.LeftButton) {
                                        startX = mouse.x;
                                        startY = mouse.y;
                                        lastX = mouse.x;
                                        lastTime = Date.now();
                                        velocityX = 0;
                                        dragActive = false;
                                        snapAnim.stop();
                                        flyOutAnim.stop();
                                    }
                                }

                                onPositionChanged: mouse => {
                                    // Strictly NEVER drag unless mouse button is pressed down!
                                    if (!dragArea.pressed) {
                                        if (dragActive) {
                                            dragActive = false;
                                            cardRect.snapBack();
                                        }
                                        return;
                                    }
                                    if (rowWrapper.isDismissing) return;

                                    const now = Date.now();
                                    const dt = now - lastTime;
                                    if (dt > 10) {
                                        velocityX = (mouse.x - lastX) / dt;
                                        lastX = mouse.x;
                                        lastTime = now;
                                    }

                                    const dx = mouse.x - startX;
                                    const dy = mouse.y - startY;

                                    if (!dragActive) {
                                        // 8px threshold to differentiate horizontal swipe from click
                                        if (Math.abs(dx) > 8 && Math.abs(dx) > Math.abs(dy) * 1.3) {
                                            dragActive = true;
                                        } else {
                                            return;
                                        }
                                    }

                                    if (dragActive) {
                                        cardTranslate.x = dx;
                                        // Smooth progressive opacity without rotation
                                        const progress = Math.min(1.0, Math.abs(dx) / (rowWrapper.width * 0.55));
                                        cardContainer.opacity = Math.max(0.2, 1.0 - progress * 0.7);
                                    }
                                }

                                onReleased: mouse => {
                                    if (rowWrapper.isDismissing) return;

                                    if (dragActive) {
                                        dragActive = false;
                                        const dx = cardTranslate.x;
                                        // Effortless dismiss: 48px or fast flick velocity > 0.32 px/ms!
                                        const distanceThreshold = Math.max(48, rowWrapper.width * 0.18);
                                        const isFlick = Math.abs(velocityX) > 0.32 && ((velocityX > 0 && dx > 15) || (velocityX < 0 && dx < -15));
                                        const isPastDistance = Math.abs(dx) > distanceThreshold;

                                        if (isFlick || isPastDistance) {
                                            const toRight = isFlick ? (velocityX > 0) : (dx > 0);
                                            cardRect.flyOut(toRight);
                                        } else {
                                            cardRect.snapBack();
                                        }
                                    } else {
                                        // Single click to open default action
                                        if (mouse.button === Qt.LeftButton && Math.abs(mouse.x - startX) < 8 && Math.abs(mouse.y - startY) < 8) {
                                            root.open(rowWrapper.index);
                                        }
                                    }
                                }

                                onCanceled: {
                                    if (dragActive) {
                                        dragActive = false;
                                        cardRect.snapBack();
                                    }
                                }
                            }

                            // Inner Content Layout (z: 2 above dragArea)
                            ColumnLayout {
                                id: cardInnerCol
                                z: 2
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.top: parent.top
                                anchors.margins: 12
                                anchors.leftMargin: 16
                                anchors.rightMargin: 14
                                spacing: 5

                                // Top Header Row: App Icon + App Name + Time + Red Close Button
                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 8

                                    Kirigami.Icon {
                                        Layout.preferredWidth: 20
                                        Layout.preferredHeight: 20
                                        Layout.alignment: Qt.AlignVCenter
                                        source: rowWrapper.model.applicationIconName || rowWrapper.model.iconName || "dialog-information"
                                        fallback: "dialog-information"
                                    }

                                    PixelLabel {
                                        Layout.fillWidth: true
                                        Layout.alignment: Qt.AlignVCenter
                                        text: rowWrapper.model.applicationName || ""
                                        font.pixelSize: 12
                                        font.weight: Font.Medium
                                        opacity: 0.7
                                        elide: Text.ElideRight
                                    }

                                    PixelLabel {
                                        Layout.alignment: Qt.AlignVCenter
                                        text: { root.tick; return root.ago(rowWrapper.model.created); }
                                        font.pixelSize: 11
                                        opacity: 0.5
                                    }

                                    // Refined close (×) button: neutral at rest, red on hover
                                    Rectangle {
                                        id: closeBtn
                                        z: 3
                                        Layout.preferredWidth: 24
                                        Layout.preferredHeight: 24
                                        Layout.alignment: Qt.AlignVCenter
                                        radius: width / 2
                                        readonly property color neg: Kirigami.Theme.negativeTextColor
                                        readonly property color fg: Kirigami.Theme.textColor
                                        color: closeArea.pressed
                                            ? Qt.rgba(neg.r, neg.g, neg.b, 0.26)
                                            : (closeArea.containsMouse
                                                ? Qt.rgba(neg.r, neg.g, neg.b, 0.16)
                                                : Qt.rgba(fg.r, fg.g, fg.b, 0.07))
                                        scale: closeArea.pressed ? 0.9 : 1.0
                                        Behavior on color { ColorAnimation { duration: 140 } }
                                        Behavior on scale { NumberAnimation { duration: 90; easing.type: Easing.OutCubic } }

                                        PixelIcon {
                                            anchors.centerIn: parent
                                            source: Qt.resolvedUrl("../icons/close.svg")
                                            size: 14
                                            color: closeArea.containsMouse ? closeBtn.neg : closeBtn.fg
                                            opacity: closeArea.containsMouse ? 1.0 : 0.6
                                            Behavior on opacity { NumberAnimation { duration: 140 } }
                                        }

                                        MouseArea {
                                            id: closeArea
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: cardRect.dismissDirectly()
                                        }

                                        QQC2.ToolTip.visible: closeArea.containsMouse
                                        QQC2.ToolTip.delay: 700
                                        QQC2.ToolTip.text: i18n("Dismiss")
                                    }
                                }

                                // Title / Summary (+ expand chevron in compact mode)
                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 6

                                    PixelLabel {
                                        Layout.fillWidth: true
                                        text: rowWrapper.model.summary || ""
                                        font.pixelSize: 14
                                        font.bold: true
                                        elide: Text.ElideRight
                                    }

                                    // Small chevron: down = show details, up = hide them
                                    Rectangle {
                                        id: expandBtn
                                        z: 3
                                        visible: root.compactMode && rowWrapper.hasDetails
                                        Layout.preferredWidth: 24
                                        Layout.preferredHeight: 24
                                        Layout.alignment: Qt.AlignVCenter
                                        radius: width / 2
                                        readonly property color fg: Kirigami.Theme.textColor
                                        color: expandArea.pressed
                                            ? Qt.rgba(fg.r, fg.g, fg.b, 0.20)
                                            : (expandArea.containsMouse
                                                ? Qt.rgba(fg.r, fg.g, fg.b, 0.13)
                                                : Qt.rgba(fg.r, fg.g, fg.b, 0.07))
                                        scale: expandArea.pressed ? 0.9 : 1.0
                                        Behavior on color { ColorAnimation { duration: 140 } }
                                        Behavior on scale { NumberAnimation { duration: 90; easing.type: Easing.OutCubic } }

                                        PixelIcon {
                                            anchors.centerIn: parent
                                            source: Qt.resolvedUrl("../icons/chevron-down.svg")
                                            size: 18
                                            color: expandBtn.fg
                                            opacity: expandArea.containsMouse ? 1.0 : 0.7
                                            rotation: rowWrapper.expanded ? 180 : 0
                                            Behavior on rotation { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
                                        }

                                        MouseArea {
                                            id: expandArea
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: rowWrapper.expanded = !rowWrapper.expanded
                                        }

                                        QQC2.ToolTip.visible: expandArea.containsMouse
                                        QQC2.ToolTip.delay: 700
                                        QQC2.ToolTip.text: rowWrapper.expanded ? i18n("Show less") : i18n("Show details")
                                    }
                                }

                                // Body Text
                                PixelLabel {
                                    visible: rowWrapper.hasBody && rowWrapper.showDetails
                                    Layout.fillWidth: true
                                    text: rowWrapper.bodyPlain
                                    font.pixelSize: 12
                                    opacity: 0.78
                                    elide: Text.ElideRight
                                    maximumLineCount: 3
                                    wrapMode: Text.WordWrap
                                }

                                // Action Buttons Row (if any, z: 3)
                                RowLayout {
                                    id: actionsRow
                                    z: 3
                                    Layout.fillWidth: true
                                    Layout.topMargin: 4
                                    spacing: 6
                                    visible: rowWrapper.hasActions && rowWrapper.showDetails

                                    Repeater {
                                        model: rowWrapper.actionsList
                                        delegate: Rectangle {
                                            id: actionBtn
                                            required property var modelData
                                            required property int index

                                            Layout.fillWidth: true
                                            Layout.preferredHeight: 28
                                            radius: 10
                                            color: actArea.pressed
                                                ? Kirigami.ColorUtils.tintWithAlpha(Kirigami.Theme.alternateBackgroundColor, Kirigami.Theme.textColor, 0.22)
                                                : (actArea.containsMouse
                                                    ? Kirigami.ColorUtils.tintWithAlpha(Kirigami.Theme.alternateBackgroundColor, Kirigami.Theme.textColor, 0.12)
                                                    : Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.08))
                                            Behavior on color { ColorAnimation { duration: 120 } }

                                            PixelLabel {
                                                anchors.centerIn: parent
                                                text: actionBtn.modelData.label || actionBtn.modelData.text || String(actionBtn.modelData)
                                                font.pixelSize: 11
                                                font.weight: Font.Medium
                                                elide: Text.ElideRight
                                            }

                                            MouseArea {
                                                id: actArea
                                                anchors.fill: parent
                                                hoverEnabled: true
                                                cursorShape: Qt.PointingHandCursor
                                                onClicked: {
                                                    try {
                                                        notifs.invokeAction(notifs.index(rowWrapper.index, 0), actionBtn.modelData.id || actionBtn.index);
                                                    } catch (e) {
                                                        root.open(rowWrapper.index);
                                                    }
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }

                        // Snap-back animation (with bouncy spring overshoot)
                        ParallelAnimation {
                            id: snapAnim
                            NumberAnimation {
                                target: cardTranslate
                                property: "x"
                                to: 0
                                duration: 300
                                easing.type: Easing.OutBack
                                easing.overshoot: 1.25
                            }
                            NumberAnimation {
                                target: cardContainer
                                property: "opacity"
                                to: 1.0
                                duration: 200
                            }
                        }

                        // Fly-out animation (flat horizontal momentum)
                        ParallelAnimation {
                            id: flyOutAnim
                            property real toX: 0

                            NumberAnimation {
                                target: cardTranslate
                                property: "x"
                                to: flyOutAnim.toX
                                duration: 180
                                easing.type: Easing.OutCubic
                            }
                            NumberAnimation {
                                target: cardContainer
                                property: "opacity"
                                to: 0
                                duration: 160
                            }
                            onFinished: {
                                rowWrapper.isDismissing = true;
                                dismissTimer.start();
                            }
                        }

                        // "Clear all": slide this card out, staggered by its position
                        Connections {
                            target: root
                            function onClearAllRequested() {
                                if (!rowWrapper.inRange || rowWrapper.isDismissing) return;
                                staggerTimer.interval = Math.min(rowWrapper.index * 45, 360);
                                staggerTimer.restart();
                            }
                        }

                        Timer {
                            id: staggerTimer
                            repeat: false
                            onTriggered: cardRect.dismissDirectly()
                        }

                        Timer {
                            id: dismissTimer
                            interval: 230
                            repeat: false
                            onTriggered: {
                                root.dismiss(rowWrapper.index);
                            }
                        }
                    }
                }
            }
        }

        // ---------------- Interactive Expand/Collapse More Button ----------------
        Rectangle {
            id: moreBtn
            visible: root.total > root.configuredMax
            Layout.fillWidth: true
            Layout.preferredHeight: 38
            radius: 19
            color: moreMouse.pressed
                ? Kirigami.ColorUtils.tintWithAlpha(Kirigami.Theme.alternateBackgroundColor, Kirigami.Theme.textColor, 0.18)
                : (moreMouse.containsMouse
                    ? Kirigami.ColorUtils.tintWithAlpha(Kirigami.Theme.alternateBackgroundColor, Kirigami.Theme.textColor, 0.10)
                    : Kirigami.ColorUtils.tintWithAlpha(Kirigami.Theme.alternateBackgroundColor, Kirigami.Theme.textColor, 0.05))
            border.width: 1
            border.color: Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.06)

            Behavior on color { ColorAnimation { duration: 150 } }

            RowLayout {
                anchors.centerIn: parent
                spacing: 8

                PixelIcon {
                    source: Qt.resolvedUrl("../icons/chevron-right.svg")
                    size: 15
                    rotation: root.showAllExpanded ? -90 : 90 // Points up when expanded, down when collapsed
                    color: Kirigami.Theme.textColor
                    opacity: moreMouse.containsMouse ? 1.0 : 0.7
                    Behavior on rotation { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
                }

                PixelLabel {
                    text: root.showAllExpanded
                        ? i18n("Show less")
                        : i18n("+ %1 more notifications", root.total - root.configuredMax)
                    font.pixelSize: 12
                    font.weight: Font.Medium
                    opacity: moreMouse.containsMouse ? 1.0 : 0.8
                }
            }

            MouseArea {
                id: moreMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    root.showAllExpanded = !root.showAllExpanded;
                }
            }
        }
    }
}
