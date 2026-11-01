import QtQuick

// Shell-based system actions and state that have no suitable QML API:
// Night Light, Keep Awake (caffeine), dark mode, screen recording, screenshots,
// session actions (lock / sleep / restart / shut down / log out) and launching
// apps. Kept in one isolated file, loaded through a Loader in main.qml.
Item {
    id: root
    visible: false

    property bool active: false

    // ---- Configuration (set from main.qml) ----------------------------------
    property int nightLightTemperature: 0        // 0 = do not touch the system value
    property string darkScheme: "BreezeDark"
    property string lightScheme: "BreezeLight"
    property int screenshotMode: 0
    property int recordMode: 0
    property int screenshotDelayMs: 600
    property bool confirmSession: true

    // ---- State ----------------------------------------------------------------
    property bool nightLightOn: false
    property int nightTemperature: 4500
    property bool caffeineOn: false
    property bool darkModeOn: false
    property bool recording: false
    property bool darkModeAvailable: false
    property bool nightLightAvailable: true
    property bool lockAvailable: true

    ShellRunner { id: shell }

    // One marker keeps the caffeine helper identifiable (and killable) without
    // touching any other `sleep` on the system.
    readonly property string caffeineMarker: "2147483646"

    readonly property string statusCmd:
        "echo '##nl'; kreadconfig6 --file kwinrc --group NightColor --key Active; "
        + "echo '##nltemp'; kreadconfig6 --file kwinrc --group NightColor --key NightTemperature; "
        + "echo '##caf'; pgrep -f 'sleep 21474836[4]6' >/dev/null && echo yes || echo no; "
        + "echo '##scheme'; kreadconfig6 --file kdeglobals --group General --key ColorScheme; "
        + "echo '##schemecmd'; command -v plasma-apply-colorscheme >/dev/null && echo yes || echo no; "
        + "echo '##rec'; pgrep -x spectacle >/dev/null && echo yes || echo no; "
        + "echo '##end'"

    property double busySince: 0

    function refresh() {
        if (busySince > 0 && Date.now() - busySince < 6000)
            return;                       // (a hung command can not block us forever)
        busySince = Date.now();
        shell.run(statusCmd, function (out) {
            busySince = 0;
            const get = function (key) {
                const m = new RegExp("##" + key + "\\n([^#]*)").exec(out);
                return m ? m[1].trim() : "";
            };
            nightLightOn = get("nl") === "true";
            const temp = parseInt(get("nltemp"));
            if (!isNaN(temp) && Date.now() - lastTempWrite > 2000)
                nightTemperature = temp;
            caffeineOn = get("caf") === "yes";
            darkModeAvailable = get("schemecmd") === "yes";
            darkModeOn = /dark/i.test(get("scheme"));
            recording = get("rec") === "yes";
        });
    }

    // Only while the popup is open (one refresh on open, then every 4 s).
    Timer {
        interval: 4000
        running: root.active
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }

    // ---- Night Light ------------------------------------------------------------
    function setNightLight(on) {
        nightLightOn = on;
        let cmd = "kwriteconfig6 --file kwinrc --group NightColor --key Active " + (on ? "true" : "false");
        if (on && nightLightTemperature >= 1000)
            cmd += " && kwriteconfig6 --file kwinrc --group NightColor --key NightTemperature " + nightLightTemperature;
        cmd += " && busctl --user call org.kde.KWin /KWin org.kde.KWin reconfigure";
        shell.run(cmd, function () { refresh(); });
    }
    function toggleNightLight() { setNightLight(!nightLightOn); }

    // Colour temperature slider (throttled: every change rewrites kwinrc).
    property double lastTempWrite: 0
    property int pendingTemperature: 0
    function setNightTemperature(kelvin) {
        kelvin = Math.max(1000, Math.min(6500, Math.round(kelvin / 100) * 100));
        nightTemperature = kelvin;
        pendingTemperature = kelvin;
        lastTempWrite = Date.now();
        tempTimer.restart();
    }
    Timer {
        id: tempTimer
        interval: 300
        onTriggered: shell.fire("kwriteconfig6 --file kwinrc --group NightColor --key NightTemperature "
                                + root.pendingTemperature
                                + " && busctl --user call org.kde.KWin /KWin org.kde.KWin reconfigure")
    }

    // ---- Keep awake ---------------------------------------------------------------
    function setCaffeine(on) {
        caffeineOn = on;
        if (on) {
            shell.run(
                "if command -v kde-inhibit >/dev/null 2>&1; then "
                + "setsid -f kde-inhibit --power --screenSaver sleep " + caffeineMarker + " >/dev/null 2>&1; "
                + "else setsid -f systemd-inhibit --what=idle:sleep --who=PixelControl --why=KeepAwake --mode=block "
                + "sleep " + caffeineMarker + " >/dev/null 2>&1; fi",
                function () { refresh(); });
        } else {
            shell.run("pkill -f 'sleep 21474836[4]6'", function () { refresh(); });
        }
    }
    function toggleCaffeine() { setCaffeine(!caffeineOn); }

    // ---- Dark mode ------------------------------------------------------------------
    function toggleDarkMode() {
        darkModeOn = !darkModeOn;
        shell.run("plasma-apply-colorscheme " + shell.q(darkModeOn ? darkScheme : lightScheme),
                  function () { refresh(); });
    }

    // ---- Screenshots / recording ------------------------------------------------------
    readonly property var screenshotFlags: ["-r", "-f", "-a", "-u", "-m", "-g"]
    readonly property var recordFlags: ["r", "s", "w"]

    function takeScreenshot() {
        const flag = screenshotFlags[screenshotMode] || "-r";
        const delay = (screenshotDelayMs / 1000).toFixed(2);
        // The delay gives the popup time to close so it is not in the picture.
        shell.detach("sleep " + delay + "; spectacle " + (flag === "-g" ? "" : flag + " ") );
    }

    function toggleRecording() {
        const mode = recordFlags[recordMode] || "r";
        // Running the same record command again asks the running Spectacle to
        // finish the recording (same behaviour as its global shortcuts).
        shell.detach("sleep " + (recording ? "0" : (screenshotDelayMs / 1000).toFixed(2))
                     + "; spectacle -b -R " + mode);
        recording = !recording;
        refreshLater.restart();
    }
    Timer { id: refreshLater; interval: 1500; onTriggered: root.refresh() }

    // ---- Session -------------------------------------------------------------------------
    function lockScreen() { shell.fire("loginctl lock-session"); }
    function sleep() { shell.fire("systemctl suspend"); }
    function hibernate() { shell.fire("systemctl hibernate"); }

    function prompt(method, fallback) {
        if (confirmSession)
            shell.fire("busctl --user call org.kde.LogoutPrompt /LogoutPrompt org.kde.LogoutPrompt " + method
                       + " || " + fallback);
        else
            shell.fire(fallback);
    }
    function shutdown() { prompt("promptShutDown", "systemctl poweroff"); }
    function reboot() { prompt("promptReboot", "systemctl reboot"); }
    function logout() { prompt("promptLogout", "qdbus6 org.kde.Shutdown /Shutdown logout || loginctl terminate-user $USER"); }
    function promptAll() { shell.fire("busctl --user call org.kde.LogoutPrompt /LogoutPrompt org.kde.LogoutPrompt promptAll || systemctl poweroff"); }

    // ---- Launching ---------------------------------------------------------------------------
    function launch(command) {
        if (command && command.trim().length > 0)
            shell.detach(command);
    }
    function openKcm(name) { shell.detach("kcmshell6 " + name); }
}
