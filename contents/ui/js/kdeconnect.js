.pragma library

// Helpers for talking to KDE Connect through `busctl` / `kdeconnect-cli`.
// Pure functions only (unit-tested with node).

// `busctl get-property` prints "<type> <value>", e.g.  i 85 | b true | s "Pixel 7"
// Returns the JS value, or undefined when the call failed / printed nothing.
function parseBusctl(text) {
    const t = (text || "").trim();
    const m = /^(as|[bniuxtqyds])\s+([\s\S]*)$/.exec(t);
    if (!m)
        return undefined;
    const type = m[1], raw = m[2].trim();
    if (type === "b")
        return raw === "true";
    if (type === "i" || type === "u" || type === "x" || type === "t" || type === "n" || type === "q" || type === "y")
        return parseInt(raw);
    if (type === "d")
        return parseFloat(raw);
    if (type === "s") {
        const s = /^"([\s\S]*)"$/.exec(raw);
        return s ? s[1].replace(/\\(["\\])/g, "$1") : raw;
    }
    if (type === "as") {
        // as <count> "a" "b"
        const out = [];
        const re = /"((?:[^"\\]|\\.)*)"/g;
        let r;
        while ((r = re.exec(raw)) !== null)
            out.push(r[1].replace(/\\(["\\])/g, "$1"));
        return out;
    }
    return raw;
}

// "kdeconnect-cli -l --id-name-only" -> [{ id, name }]
function parseDevices(out) {
    const res = [];
    const lines = (out || "").split("\n");
    for (let i = 0; i < lines.length; ++i) {
        const m = /^([0-9a-fA-F_]{8,})\s+(.+)$/.exec(lines[i].trim());
        if (m)
            res.push({ id: m[1], name: m[2].trim() });
    }
    return res;
}

function sections(out) {
    const res = {};
    let key = null;
    const lines = (out || "").split("\n");
    for (let i = 0; i < lines.length; ++i) {
        if (lines[i].indexOf("##") === 0) {
            key = lines[i].substring(2).trim();
            res[key] = "";
        } else if (key !== null) {
            res[key] += lines[i] + "\n";
        }
    }
    return res;
}

// Device ids are hex, but they end up in a shell command: refuse anything else.
function safeId(id) {
    return /^[0-9a-zA-Z_]+$/.test(id || "") ? id : "";
}

// Shell snippet that prints the paired devices ("id name" per line) under ##paired
// and the ids of the reachable ones under ##reach. Uses the daemon over D-Bus, so
// no heavy `kdeconnect-cli` process has to be started just to poll.
var DEVICES_SNIPPET =
    "ids() { busctl --user call org.kde.kdeconnect /modules/kdeconnect org.kde.kdeconnect.daemon devices bb $1 $2 2>/dev/null"
    + " | grep -o '\"[^\"]*\"' | tr -d '\"'; }; "
    + "echo '##cli'; command -v kdeconnect-cli >/dev/null 2>&1 && echo yes; "
    + "echo '##paired'; for d in $(ids false true); do "
    + "n=$(busctl --user get-property org.kde.kdeconnect /modules/kdeconnect/devices/$d org.kde.kdeconnect.device name 2>/dev/null"
    + " | sed 's/^s \"//; s/\"$//'); echo \"$d $n\"; done; "
    + "echo '##reach'; ids true true; ";

// -> [{ id, name, reachable }]
function pairedWithReach(pairedText, reachText) {
    const reach = (reachText || "").split("\n").map(function (l) { return l.trim(); }).filter(function (l) { return l.length > 0; });
    return parseDevices(pairedText).map(function (d) {
        return { id: d.id, name: d.name, reachable: reach.indexOf(d.id) >= 0 };
    });
}

