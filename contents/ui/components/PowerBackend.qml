import QtQuick
import org.kde.plasma.plasma5support as P5Support

// All system access for battery + power profiles lives in THIS one file.
// It is loaded through a Loader in main.qml, so if this file (or the module it
// imports) ever breaks on a future Plasma, only battery/power-mode stop working;
// the rest of the widget still loads.
//
// D-Bus interfaces used (both on the system bus, queried with `busctl`):
//   * org.freedesktop.UPower  /org/freedesktop/UPower/devices/DisplayDevice
//       -> Percentage, State, IsPresent   (battery)
//   * org.freedesktop.UPower.PowerProfiles  ActiveProfile (read/write)
//       -> "power-saver" | "balanced" | "performance"
//     (falls back to the legacy net.hadess.PowerProfiles name)
Item {
    id: root
    visible: false

    property bool active: false            // popup open -> poll faster / read the profile

    // ---- Battery -----------------------------------------------------------
    property bool batteryPresent: false
    property int batteryPercent: 0
    property bool batteryCharging: false

    // ---- Power profile -----------------------------------------------------
    property string profile: ""            // "" = unknown / unavailable
    property bool profileBusy: false
    readonly property bool profileAvailable: profile !== ""

    readonly property var profileOrder: ["power-saver", "balanced", "performance"]
    readonly property var profileLabels: ({
        "power-saver": i18n("Power Save"),
        "balanced": i18n("Balanced"),
        "performance": i18n("Performance")
    })
    readonly property var profileIcons: ({
        "power-saver": "battery-profile-powersave",
        "balanced": "power-profile-balanced-symbolic",
        "performance": "power-profile-performance-symbolic"
    })
    readonly property string profileLabel: profileLabels[profile] || profile
    readonly property string profileIcon: profileIcons[profile] || "battery-profile-powersave"

    // ---- Commands ----------------------------------------------------------
    readonly property string batteryCmd:
        "busctl --system get-property org.freedesktop.UPower "
        + "/org/freedesktop/UPower/devices/DisplayDevice "
        + "org.freedesktop.UPower.Device Percentage State IsPresent"

    function ppd(verb, tail) {
        const modern = "busctl --system " + verb + " org.freedesktop.UPower.PowerProfiles "
            + "/org/freedesktop/UPower/PowerProfiles org.freedesktop.UPower.PowerProfiles ActiveProfile" + tail;
        const legacy = "busctl --system " + verb + " net.hadess.PowerProfiles "
            + "/net/hadess/PowerProfiles net.hadess.PowerProfiles ActiveProfile" + tail;
        return modern + " || " + legacy;
    }
    readonly property string readProfileCmd: ppd("get-property", "")

    // ---- Public API --------------------------------------------------------
    // Cycles Power Save -> Balanced -> Performance -> Power Save ...
    // If a profile is not supported by the hardware (set fails), it is skipped.
    function cycleProfile() {
        if (profileBusy || !profileAvailable)
            return;
        profileBusy = true;
        cycleStep = 1;
        trySetNext();
    }

    // ---- Internals ---------------------------------------------------------
    property int cycleStep: 1
    property string pendingTarget: ""
    property string lastSetCmd: ""

    function trySetNext() {
        const n = profileOrder.length;
        const base = profileOrder.indexOf(profile);
        pendingTarget = profileOrder[(base + cycleStep + n) % n];
        lastSetCmd = ppd("set-property", " s " + pendingTarget);
        exec.connectSource(lastSetCmd);
    }

    function handle(source, out, code) {
        if (source === batteryCmd) {
            const lines = out.trim().split("\n");
            if (code === 0 && lines.length >= 3) {
                // busctl prints e.g.  d 87  /  u 2  /  b true
                batteryPercent = Math.round(parseFloat(lines[0].split(" ")[1]));
                const state = parseInt(lines[1].split(" ")[1]);   // 1 = charging
                batteryCharging = state === 1;
                batteryPresent = lines[2].indexOf("true") !== -1;
            } else {
                batteryPresent = false;
            }
        } else if (source === readProfileCmd) {
            if (profileBusy)
                return;                       // don't fight an in-flight change
            const m = /"([^"]+)"/.exec(out);  // s "balanced"
            profile = (code === 0 && m) ? m[1] : "";
        } else if (source === lastSetCmd) {
            if (code === 0) {
                profile = pendingTarget;
                profileBusy = false;
                exec.connectSource(readProfileCmd);   // confirm what the system really did
            } else if (cycleStep < profileOrder.length - 1) {
                cycleStep++;                          // unsupported profile: try the next one
                trySetNext();
            } else {
                profileBusy = false;
            }
        }
    }

    P5Support.DataSource {
        id: exec
        engine: "executable"
        connectedSources: []
        onNewData: (source, data) => {
            exec.disconnectSource(source);
            root.handle(source, data["stdout"] || "", data["exit code"]);
        }
    }

    // Closed popup: battery only, once a minute (it feeds the tooltip).
    Timer {
        interval: root.active ? 15000 : 60000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: exec.connectSource(root.batteryCmd)
    }
    // The power profile is only shown inside the popup.
    Timer {
        interval: 8000
        running: root.active
        repeat: true
        triggeredOnStart: true
        onTriggered: exec.connectSource(root.readProfileCmd)
    }
}
