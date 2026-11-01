import QtQuick
import "../js/audio.js" as Audio

// Everything audio-related (speaker volume, microphone, devices, per-app
// volumes, "microphone in use" detection) lives here and talks to the sound
// server through `pactl`. That works on PulseAudio AND on PipeWire (via
// pipewire-pulse), which is what practically every Plasma 6 system runs.
//
// Loaded through a Loader in main.qml: if `pactl` is missing, only the audio
// parts of the widget go quiet; everything else keeps working.
Item {
    id: root
    visible: false

    // ---- Inputs --------------------------------------------------------------
    property bool active: false          // popup is open  -> poll fast
    property bool detailsActive: false   // audio panel is open -> also list devices/apps
    property int activeInterval: 1500
    property int idleInterval: 5000
    property int maxVolume: 100

    // ---- State ---------------------------------------------------------------
    property bool available: false
    property int volume: 0
    property bool muted: false
    property int micVolume: 0
    property bool micMuted: false
    property bool micInUse: false
    property string sinkName: ""
    property string sourceName: ""
    property string sinkDescription: ""
    property string sourceDescription: ""
    property var sinks: []
    property var sources: []
    property var playbackStreams: []

    readonly property string statusCmd:
        "export LC_ALL=C; "
        + "echo '##sink'; pactl get-default-sink; "
        + "echo '##source'; pactl get-default-source; "
        + "echo '##svol'; pactl get-sink-volume @DEFAULT_SINK@; "
        + "echo '##smute'; pactl get-sink-mute @DEFAULT_SINK@; "
        + "echo '##mvol'; pactl get-source-volume @DEFAULT_SOURCE@; "
        + "echo '##mmute'; pactl get-source-mute @DEFAULT_SOURCE@; "
        + "echo '##rec'; pactl list source-outputs"

    readonly property string detailsCmd:
        "export LC_ALL=C; "
        + "echo '##sinks'; pactl list sinks; "
        + "echo '##sources'; pactl list sources; "
        + "echo '##apps'; pactl list sink-inputs"

    property double lastVolumeWrite: 0
    property double lastMicWrite: 0
    property bool statusBusy: false
    property bool detailsBusy: false

    ShellRunner { id: shell }

    // ---- Reading -------------------------------------------------------------
    function refresh() {
        if (statusBusy)
            return;
        statusBusy = true;
        shell.run(statusCmd, function (out, code) {
            statusBusy = false;
            const s = Audio.splitSections(out);
            const vol = Audio.parsePercent(s.svol);
            if (vol < 0) {
                available = false;
                return;
            }
            available = true;
            sinkName = (s.sink || "").trim();
            sourceName = (s.source || "").trim();

            // Do not fight the user's own drag: ignore echoes of our own writes.
            if (Date.now() - lastVolumeWrite > 1200) {
                volume = vol;
                muted = Audio.parseMute(s.smute);
            }
            const mic = Audio.parsePercent(s.mvol);
            if (Date.now() - lastMicWrite > 1200 && mic >= 0) {
                micVolume = mic;
                micMuted = Audio.parseMute(s.mmute);
            }
            micInUse = Audio.countRecorders(s.rec) > 0;
        });
    }

    function refreshDetails() {
        if (detailsBusy)
            return;
        detailsBusy = true;
        shell.run(detailsCmd, function (out, code) {
            detailsBusy = false;
            const s = Audio.splitSections(out);
            const sk = Audio.parseDevices(s.sinks, "Sink");
            const sr = Audio.parseDevices(s.sources, "Source").filter(d => !d.isMonitor);
            sinks = sk;
            sources = sr;
            playbackStreams = Audio.parseStreams(s.apps, "Sink Input");
            for (let i = 0; i < sk.length; ++i)
                if (sk[i].name === sinkName)
                    sinkDescription = sk[i].description;
            for (let j = 0; j < sr.length; ++j)
                if (sr[j].name === sourceName)
                    sourceDescription = sr[j].description;
        });
    }

    // ---- Writing (throttled so dragging a slider does not spawn 100 processes)
    property int pendingVolume: -1
    property int pendingMic: -1
    property var pendingStreams: ({})

    function setVolume(percent) {
        percent = Audio.clamp(Math.round(percent), 0, maxVolume);
        volume = percent;
        pendingVolume = percent;
        lastVolumeWrite = Date.now();
        if (!writeTimer.running)
            writeTimer.start();
    }

    function setMicVolume(percent) {
        percent = Audio.clamp(Math.round(percent), 0, 100);
        micVolume = percent;
        pendingMic = percent;
        lastMicWrite = Date.now();
        if (!writeTimer.running)
            writeTimer.start();
    }

    function setStreamVolume(id, percent) {
        percent = Audio.clamp(Math.round(percent), 0, maxVolume);
        const p = pendingStreams;
        p[id] = percent;
        pendingStreams = p;
        // reflect immediately in the list
        playbackStreams = playbackStreams.map(s => s.id === id ? Object.assign({}, s, { volume: percent }) : s);
        if (!writeTimer.running)
            writeTimer.start();
    }

    Timer {
        id: writeTimer
        interval: 60
        onTriggered: {
            if (root.pendingVolume >= 0) {
                shell.fire("pactl set-sink-volume @DEFAULT_SINK@ " + root.pendingVolume + "%"
                           + (root.muted && root.pendingVolume > 0 ? "; pactl set-sink-mute @DEFAULT_SINK@ 0" : ""));
                if (root.pendingVolume > 0)
                    root.muted = false;
                root.pendingVolume = -1;
            }
            if (root.pendingMic >= 0) {
                shell.fire("pactl set-source-volume @DEFAULT_SOURCE@ " + root.pendingMic + "%");
                root.pendingMic = -1;
            }
            const p = root.pendingStreams;
            for (const id in p)
                shell.fire("pactl set-sink-input-volume " + id + " " + p[id] + "%");
            root.pendingStreams = ({});
        }
    }

    function toggleMute() {
        muted = !muted;
        lastVolumeWrite = Date.now();
        shell.fire("pactl set-sink-mute @DEFAULT_SINK@ toggle");
    }

    function toggleMicMute() {
        micMuted = !micMuted;
        lastMicWrite = Date.now();
        shell.fire("pactl set-source-mute @DEFAULT_SOURCE@ toggle");
    }

    function toggleStreamMute(id) {
        playbackStreams = playbackStreams.map(s => s.id === id ? Object.assign({}, s, { muted: !s.muted }) : s);
        shell.fire("pactl set-sink-input-mute " + id + " toggle");
    }

    function setDefaultSink(name) {
        sinkName = name;
        shell.run("pactl set-default-sink " + shell.q(name), function () {
            refresh();
            refreshDetails();
        });
    }

    function setDefaultSource(name) {
        sourceName = name;
        shell.run("pactl set-default-source " + shell.q(name), function () {
            refresh();
            refreshDetails();
        });
    }

    // ---- Polling -------------------------------------------------------------
    Timer {
        interval: root.active ? root.activeInterval : root.idleInterval
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }
    Timer {
        interval: 2500
        running: root.detailsActive
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refreshDetails()
    }
}
