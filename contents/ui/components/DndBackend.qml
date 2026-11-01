import QtQuick
import org.kde.notificationmanager as NotificationManager

// Do Not Disturb through Plasma's own notification settings (the same thing
// the notification applet toggles). Isolated in a Loader: if the module is
// missing on some distro, only this tile reports "unavailable".
Item {
    id: root
    visible: false

    NotificationManager.Settings { id: settings }

    property int tick: 0
    Timer {          // re-check expiry of timed DND once in a while
        interval: 30000
        running: true
        repeat: true
        onTriggered: root.tick++
    }

    readonly property bool active: {
        tick;
        const until = settings.notificationsInhibitedUntil;
        const t = until ? new Date(until).getTime() : NaN;
        return settings.notificationsInhibitedByApplication === true || (!isNaN(t) && t > Date.now());
    }

    function setActive(on) {
        if (on) {
            const d = new Date();
            d.setFullYear(d.getFullYear() + 1);        // "until turned off"
            settings.notificationsInhibitedUntil = d;
        } else {
            settings.revokeApplicationInhibitions();
            settings.notificationsInhibitedUntil = undefined;
        }
        settings.save();
        tick++;
    }
    function toggle() { setActive(!active); }
}
