.pragma library

// Pure parsing helpers for `pactl` output (PulseAudio and PipeWire-pulse).
// No QML or i18n in here so it can be unit-tested with plain node.

// "Volume: front-left: 42000 /  64% / -11.00 dB, front-right: ..." -> 64
function parsePercent(text) {
    const m = /(\d+)%/.exec(text || "");
    return m ? parseInt(m[1]) : -1;
}

// "Mute: yes" -> true
function parseMute(text) {
    const m = /Mute:\s*(yes|no)/i.exec(text || "");
    return m ? m[1].toLowerCase() === "yes" : false;
}

// Splits the combined status output that uses "##key" marker lines.
function splitSections(out) {
    const res = {};
    let key = null;
    const lines = (out || "").split("\n");
    for (let i = 0; i < lines.length; ++i) {
        const line = lines[i];
        if (line.indexOf("##") === 0) {
            key = line.substring(2).trim();
            res[key] = "";
        } else if (key !== null) {
            res[key] += line + "\n";
        }
    }
    return res;
}

// Parses `pactl list sinks` / `pactl list sources` verbose output.
// Returns [{ name, description, muted, volume, isMonitor }]
function parseDevices(out, header) {
    const devices = [];
    const re = new RegExp("^" + header + " #\\d+", "m");
    const blocks = (out || "").split(new RegExp("(?=^" + header + " #\\d+)", "m"));
    for (let i = 0; i < blocks.length; ++i) {
        const b = blocks[i];
        if (!re.test(b))
            continue;
        const name = /^\s*Name:\s*(.+)$/m.exec(b);
        const desc = /^\s*Description:\s*(.+)$/m.exec(b);
        if (!name)
            continue;
        devices.push({
            name: name[1].trim(),
            description: desc ? desc[1].trim() : name[1].trim(),
            muted: parseMute(b),
            volume: parsePercent((/^\s*Volume:.*$/m.exec(b) || [""])[0]),
            isMonitor: /\.monitor$/.test(name[1].trim())
        });
    }
    return devices;
}

// Parses `pactl list sink-inputs` (playback streams).
// Returns [{ id, name, subtitle, icon, muted, volume, corked }]
function parseStreams(out, header) {
    const streams = [];
    const blocks = (out || "").split(new RegExp("(?=^" + header + " #\\d+)", "m"));
    for (let i = 0; i < blocks.length; ++i) {
        const b = blocks[i];
        const id = new RegExp("^" + header + " #(\\d+)", "m").exec(b);
        if (!id)
            continue;
        const prop = function (k) {
            const m = new RegExp("^\\s*" + k.replace(/\./g, "\\.") + " = \"(.*)\"\\s*$", "m").exec(b);
            return m ? m[1] : "";
        };
        const name = prop("application.name") || prop("media.name") || ("#" + id[1]);
        streams.push({
            id: parseInt(id[1]),
            name: name,
            subtitle: prop("media.name") !== name ? prop("media.name") : "",
            icon: prop("application.icon_name"),
            muted: parseMute(b),
            volume: parsePercent((/^\s*Volume:.*$/m.exec(b) || [""])[0]),
            corked: /Corked:\s*yes/i.test(b)
        });
    }
    return streams;
}

// Counts recording streams that are real apps (not volume-meter peeks).
function countRecorders(out) {
    const streams = parseStreams(out, "Source Output");
    let n = 0;
    for (let i = 0; i < streams.length; ++i) {
        const s = streams[i];
        if (s.corked)
            continue;
        if (/pavucontrol|plasmashell|org\.kde\.plasma\.pa|PulseAudio Volume Meter/i.test(s.name))
            continue;
        n++;
    }
    return n;
}

function clamp(v, lo, hi) {
    return Math.max(lo, Math.min(hi, v));
}

function formatTime(us) {
    if (!(us > 0))
        return "0:00";
    const s = Math.floor(us / 1000000);
    const m = Math.floor(s / 60);
    const h = Math.floor(m / 60);
    const pad = function (n) { return n < 10 ? "0" + n : "" + n; };
    return h > 0 ? h + ":" + pad(m % 60) + ":" + pad(s % 60) : m + ":" + pad(s % 60);
}
