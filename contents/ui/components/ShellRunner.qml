import QtQuick
import org.kde.plasma.plasma5support as P5Support

// Tiny wrapper around the "executable" data engine.
//
//   shell.run("some command", function (stdout, exitCode, stderr) { ... })
//   shell.fire("some command")            // fire and forget
//   shell.detach("konsole")               // start a GUI app, fully detached
//
// Every call gets a unique "#N" comment appended, so running the exact same
// command twice in a row (e.g. a toggle) always executes both times.
Item {
    id: root
    visible: false

    property int seq: 0
    property var callbacks: ({})

    // Single-quote a value for safe use inside `sh -c`.
    function q(value) {
        return "'" + String(value).replace(/'/g, "'\\''") + "'";
    }

    function run(cmd, callback) {
        const source = cmd + " #pc" + (++seq);
        if (callback)
            callbacks[source] = callback;
        exec.connectSource(source);
    }

    function fire(cmd) {
        run(cmd, null);
    }

    // Start something that must outlive this widget (apps, long-running helpers).
    function detach(cmd) {
        fire("setsid -f sh -c " + q(cmd) + " >/dev/null 2>&1 </dev/null");
    }

    P5Support.DataSource {
        id: exec
        engine: "executable"
        connectedSources: []
        onNewData: (source, data) => {
            exec.disconnectSource(source);
            const cb = root.callbacks[source];
            if (cb) {
                delete root.callbacks[source];
                cb(data["stdout"] || "", data["exit code"], data["stderr"] || "");
            }
        }
    }
}
