import QtQuick
import "../js/kdeconnect.js" as KC

// KDE Connect integration through the session D-Bus (busctl) and kdeconnect-cli.
// No QML plugin needed, so it keeps working across KDE Connect versions; every
// missing plugin simply reports "not available" (-1 / empty).
Item {
    id: root
    visible: false

    property bool active: false        // popup open and something needs the phone -> poll
    property bool wanted: false        // (kept for main.qml: something configured needs the phone)
    property bool detailed: false      // the phone page is open -> read everything, poll faster
    property string manualId: ""       // picked in the phone page chooser (only matters with 2+ phones)

    // ---- state ---------------------------------------------------------------
    property bool cliAvailable: false
    property var devices: []           // [{ id, name, reachable }] the phones connected right now
    property string deviceId: ""
    readonly property string deviceName: {
        for (let i = 0; i < devices.length; ++i)
            if (devices[i].id === deviceId)
                return devices[i].name;
        return "";
    }
    readonly property bool reachable: {
        for (let i = 0; i < devices.length; ++i)
            if (devices[i].id === deviceId)
                return devices[i].reachable;
        return false;
    }


    property int battery: -1
    property bool charging: false
    property int phoneVolume: -1
    property bool isPlaying: false
    property string mediaTitle: ""
    property string mediaArtist: ""
    property string player: ""
    property var players: []
    property string networkType: ""
    property int signalStrength: -1

    readonly property bool hasBattery: battery >= 0
    // KDE Connect reads / sets the phone volume THROUGH a media player on the phone.
    // With no player on the phone there is nothing to read or write.
    readonly property bool hasVolume: players.length > 0 && phoneVolume >= 0
    readonly property int volumePercent: hasVolume ? phoneVolume : 0
    readonly property bool hasMedia: players.length > 0 || mediaTitle !== ""

    readonly property string svc: "org.kde.kdeconnect"
    readonly property string basePath: "/modules/kdeconnect/devices/" + deviceId

    ShellRunner { id: shell }

    function selectDevice(id) {
        manualId = KC.safeId(id);
        refresh();
    }

    // ---- reading -----------------------------------------------------------------
    property double busySince: 0
    function isBusy() { return busySince > 0 && Date.now() - busySince < 8000; }   // watchdog

    function refresh() {
        if (isBusy())
            return;
        busySince = Date.now();
        shell.run(KC.DEVICES_SNIPPET + "echo '##end'", function (out) {
            busySince = 0;
            const s = KC.sections(out);
            const list = KC.pairedWithReach(s.paired, s.reach);
            devices = list.filter(d => d.reachable);
            cliAvailable = (s.cli || "").indexOf("yes") >= 0 || list.length > 0;

            // Which phone? The connected one (the one picked in the panel, if still connected).
            let id = "";
            const connected = list.filter(d => d.reachable);
            if (manualId !== "" && connected.some(d => d.id === manualId))
                id = manualId;
            else if (deviceId !== "" && connected.some(d => d.id === deviceId))
                id = deviceId;
            else if (connected.length > 0)
                id = connected[0].id;
            deviceId = KC.safeId(id);
            if (reachable)
                refreshDevice();
            else
                clearDevice();
        });
    }

    function clearDevice() {
        battery = -1; charging = false; phoneVolume = -1; isPlaying = false;
        mediaTitle = ""; mediaArtist = ""; player = ""; players = [];
        networkType = ""; signalStrength = -1;
    }

    property double lastVolumeWrite: 0

    function refreshDevice() {
        if (deviceId === "")
            return;
        const id = deviceId;
        // Light mode (popup open on another page): battery + volume only = 3 calls.
        // Full mode (the phone page is open): everything.
        let cmd = "D=/modules/kdeconnect/devices/" + id + "; "
            + "busctl --user call org.kde.kdeconnect $D/mprisremote org.kde.kdeconnect.device.mprisremote requestPlayerList >/dev/null 2>&1; sleep 0.15; "
            + (player !== "" && players.indexOf(player) >= 0 ? kick(player) : "")
            + "g() { busctl --user get-property org.kde.kdeconnect $D/$1 org.kde.kdeconnect.device.$1 $2 2>/dev/null; }; "
            + "echo '##charge'; g battery charge; "
            + "echo '##charging'; g battery isCharging; "
            + "echo '##vol'; g mprisremote volume; "
            + "echo '##player'; g mprisremote player; "
            + "echo '##players'; g mprisremote playerList";
        if (detailed)
            cmd += "; echo '##playing'; g mprisremote isPlaying; "
                + "echo '##title'; g mprisremote title; "
                + "echo '##artist'; g mprisremote artist; "
                + "echo '##now'; g mprisremote nowPlaying; "
                + "echo '##net'; g connectivity_report cellularNetworkType; "
                + "echo '##sig'; g connectivity_report cellularNetworkStrength";
        const full = detailed;
        shell.run(cmd, function (out) {
            if (id !== deviceId)
                return;
            const s = KC.sections(out);
            const num = function (k, d) { const v = KC.parseBusctl(s[k]); return typeof v === "number" ? v : d; };
            const str = function (k) { const v = KC.parseBusctl(s[k]); return typeof v === "string" ? v : ""; };
            battery = num("charge", -1);
            charging = KC.parseBusctl(s.charging) === true;
            const pl = KC.parseBusctl(s.players);
            players = Array.isArray(pl) ? pl : [];
            player = str("player");
            const recent = Date.now() - lastVolumeWrite < 3500;   // never overwrite what we just set

            if (players.length > 0) {
                // The phone only reports a volume for the SELECTED player; with none
                // selected KDE Connect answers 0. Select the first one, then read again.
                if (player === "" || players.indexOf(player) < 0) {
                    selectBestPlayer(players);
                } else if (!recent) {
                    phoneVolume = num("vol", -1);
                }
            } else {
                phoneVolume = -1;
            }
            if (full) {
                isPlaying = KC.parseBusctl(s.playing) === true;
                mediaTitle = str("title") || str("now");
                mediaArtist = str("artist");
                networkType = str("net");
                signalStrength = num("sig", -1);
            }
        });
    }

    Timer { id: settle; interval: 900; onTriggered: root.refreshDevice() }

    // The phone does NOT push volume changes made on the phone itself, and KDE Connect
    // only keeps the last value it received. Selecting the player makes the desktop plugin
    // send "requestNowPlaying + requestVolume" to the phone, so we re-select it (through ""
    // so it counts as a change) and give the phone a moment to answer before reading.
    function kick(name) {
        const base = "busctl --user set-property org.kde.kdeconnect " + basePath
                     + "/mprisremote org.kde.kdeconnect.device.mprisremote player s ";
        return base + "'' ; " + base + shell.q(name) + "; sleep 0.35; ";
    }

    // Fast, light read of just the volume (only while the popup is open).
    property bool volBusy: false
    function pollVolume() {
        if (volBusy || deviceId === "" || player === "" || players.length === 0 || pendingVolume >= 0)
            return;
        if (Date.now() - lastVolumeWrite < 3500)
            return;                          // don't fight a value the user just set
        volBusy = true;
        const id = deviceId;
        shell.run(kick(player) + "busctl --user get-property org.kde.kdeconnect " + basePath
                  + "/mprisremote org.kde.kdeconnect.device.mprisremote volume 2>/dev/null",
                  function (out) {
            volBusy = false;
            if (id !== deviceId || pendingVolume >= 0 || Date.now() - lastVolumeWrite < 3500)
                return;
            const v = KC.parseBusctl(out);
            if (typeof v === "number" && v >= 0)
                phoneVolume = v;
        });
    }
    Timer {
        interval: 1500
        running: root.active && root.players.length > 0
        repeat: true
        onTriggered: root.pollVolume()
    }

    // mprisremote only reports a volume for the SELECTED player. Select the one that is
    // playing right now; if none is, the first open one (the phone volume is the same).
    property bool selecting: false
    function selectBestPlayer(list) {
        if (selecting || deviceId === "")
            return;
        selecting = true;
        const id = deviceId;
        const M = basePath + "/mprisremote";
        const I = "org.kde.kdeconnect.device.mprisremote";
        const set = n => "busctl --user set-property org.kde.kdeconnect " + M + " " + I + " player s " + shell.q(n);
        let cmd = "";
        const names = list.slice(0, 5);
        for (let i = 0; i < names.length; ++i)
            cmd += set(names[i]) + "; sleep 0.25; "
                 + "[ \"$(busctl --user get-property org.kde.kdeconnect " + M + " " + I + " isPlaying 2>/dev/null)\" = 'b true' ]"
                 + " && { echo '##playing'; echo " + shell.q(names[i]) + "; exit 0; }; ";
        cmd += set(names[0]) + "; echo '##playing'; echo " + shell.q(names[0]);
        shell.run(cmd, function (out) {
            selecting = false;
            if (id !== deviceId)
                return;
            const picked = (KC.sections(out).playing || "").trim();
            player = picked !== "" ? picked : names[0];
            settle.restart();
        });
    }

    // ---- writing ---------------------------------------------------------------------
    property int pendingVolume: -1

    function setPhoneVolume(percent) {
        if (typeof percent !== "number" || !isFinite(percent) || players.length === 0)
            return;
        percent = Math.max(0, Math.min(100, Math.round(percent)));
        phoneVolume = percent;
        pendingVolume = percent;
        lastVolumeWrite = Date.now();
        volTimer.restart();
    }
    Timer {
        id: volTimer
        interval: 250
        onTriggered: {
            if (root.pendingVolume < 0 || root.deviceId === "")
                return;
            const v = root.pendingVolume;
            root.pendingVolume = -1;
            const base = "busctl --user set-property org.kde.kdeconnect " + root.basePath
                         + "/mprisremote org.kde.kdeconnect.device.mprisremote ";
            // The phone applies the volume to the SELECTED player: make sure one is selected.
            const pick = root.player === "" && root.players.length > 0
                         ? base + "player s " + shell.q(root.players[0]) + "; " : "";
            shell.fire(pick + base + "volume i " + v);
            if (pick !== "")
                root.player = root.players[0];
        }
    }

    function mediaAction(action) {      // Play, Pause, Next, Previous, Stop
        if (deviceId === "")
            return;
        shell.run("busctl --user call org.kde.kdeconnect " + basePath
                  + "/mprisremote org.kde.kdeconnect.device.mprisremote sendAction s " + action,
                  function () { refreshLater.restart(); });
    }
    function togglePlay() { mediaAction(isPlaying ? "Pause" : "Play"); }
    function setPlayer(name) {
        if (deviceId === "")
            return;
        player = name;
        shell.run("busctl --user set-property org.kde.kdeconnect " + basePath
                  + "/mprisremote org.kde.kdeconnect.device.mprisremote player s " + shell.q(name),
                  function () { refreshLater.restart(); });
    }
    Timer { id: refreshLater; interval: 600; onTriggered: root.refreshDevice() }

    // ---- phone actions -----------------------------------------------------------------
    function ring() { if (deviceId) shell.fire("kdeconnect-cli -d " + deviceId + " --ring"); }
    function ping() { if (deviceId) shell.fire("kdeconnect-cli -d " + deviceId + " --ping"); }
    function sendClipboard() { if (deviceId) shell.fire("kdeconnect-cli -d " + deviceId + " --send-clipboard"); }
    function sendFile() {
        if (!deviceId)
            return;
        shell.detach("f=$(kdialog --getopenfilename \"$HOME\" 2>/dev/null || zenity --file-selection 2>/dev/null); "
                     + "[ -n \"$f\" ] && kdeconnect-cli -d " + deviceId + " --share \"$f\"");
    }
    function browse() {
        if (deviceId)
            shell.fire("busctl --user call org.kde.kdeconnect " + basePath
                       + "/sftp org.kde.kdeconnect.device.sftp startBrowsing");
    }
    function openMessages() { shell.detach("kdeconnect-sms"); }
    function openSettings() { shell.detach("kcmshell6 kcm_kdeconnect"); }

    // ---- polling ----------------------------------------------------------------------------
    // Nothing runs while the popup is closed. On the phone page: every 4 s;
    // elsewhere (only a tile / slider needs the phone): every 20 s.
    onActiveChanged: if (active) refresh()
    Timer {
        interval: root.detailed ? 4000 : 20000
        running: root.active
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }
    onDetailedChanged: if (detailed && active) refresh()
}
