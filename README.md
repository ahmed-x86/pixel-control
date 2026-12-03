# Pixel Control

A Pixel-style quick-settings panel for **KDE Plasma 6**, built as a Plasma widget (plasmoid).
It puts sound, microphone, brightness, Wi-Fi, Bluetooth, media, power, notifications and your **phone (KDE Connect)**
in one customisable control center.

Current version: **2.5**

## Features

- **Sliders** for volume, microphone and brightness: drag or click the track, scroll the mouse wheel
  to nudge, click the icon to mute. Supports classic and Android 17 slider styles.
- **Tiles** (4 styles per tile: Round, Wide, Round 17, Wide 17, Wide 17 Soft — the last three follow the Android 17 look) for Internet, Bluetooth, Do Not Disturb, dark mode, night light, airplane
  mode, caffeine, screenshot, screen recording, power mode, KDE Connect and more. Every tile can be
  reordered, added, removed and switched between round and wide.
- **Notifications system** (end-4 / Material You inspired):
  - Standalone full-width notification cards matching the styling of the media player card.
  - Physics-based horizontal swipe-to-dismiss with velocity/flick detection and comfortable ~48px threshold.
  - Refined close (`×`) button (neutral, turns red on hover); optional compact mode with an expand/collapse arrow; configurable dismiss animation (slide right/left/instant) for × and Clear all and middle-click to dismiss instantly.
  - Interactive notification actions support.
  - Dedicated **Notifications** settings page in the configuration sidebar.
  - Configurable empty state: Card with background, clean without background, or completely hidden.
  - Interactive "+ X more" pill button with pointing-hand cursor and smooth expand/collapse.
- **Sound page**: pick the output and input device and use a per-application volume mixer.
- **Bluetooth page**: paired devices with their battery level, click to connect or disconnect.
- **Wi-Fi page**, **Power page** (lock, sleep, hibernate, log out, restart, shut down).
- **Media player card**: previous / next, click the bar to seek, click the app name to open it.
- **System tray** inside the panel.
- **Microphone indicator**: an orange icon in the header (and a dot on the widget icon) while any
  application is using the microphone.
- **Colours**: fully customisable colours and background opacity, with 3 ready-made presets and a live preview.
- **Clock & header customization**: font, weight, italic, letter spacing, colour and opacity for the clock, plus date formatting and low battery alert.
- **KDE Connect page**: phone battery and network, phone media volume, media control, ring, ping,
  send file / clipboard, browse files, messages.

## Requirements

| Needed for | Requirement |
| --- | --- |
| Everything | KDE Plasma 6 |
| Sound and microphone | `pactl` (package `pulseaudio-utils`; works with PipeWire through `pipewire-pulse`). `wpctl` is used as a fallback |
| Phone integration | KDE Connect on the laptop (`kdeconnect-cli`, and the daemon running) and the KDE Connect app on the phone, already paired |
| D-Bus queries | `busctl` (part of systemd) |
| Screenshots / recording | Spectacle (24.02 or newer for screen recording) |
| Send file (KDE Connect page) | `kdialog` or `zenity` |
| Messages (KDE Connect page) | `kdeconnect-sms` |

## Installation

```bash
kpackagetool6 -t Plasma/Applet -i kde_menu     # first install
kpackagetool6 -t Plasma/Applet -u kde_menu     # update an installed copy
plasmoidviewer -a ./kde_menu                   # try it without installing
```

If something looks wrong after an update, restart the shell:

```bash
kquitapp6 plasmashell && kstart plasmashell
```

Then add **Pixel Control** to a panel (right-click the panel → *Add Widgets*).

## KDE Connect and the phone volume slider

The phone is detected automatically: whichever phone is currently connected through KDE Connect is
used. If none is connected the widget shows *"Not connected to any device right now."*

The phone volume slider can live on the KDE Connect page, on the main page
(*Settings → Layout → Sliders*) or behind a tile (*Settings → Layout → Tiles → KDE Connect*).

### How it works

`kdeconnect-cli` has **no** option for audio volume. The phone's media volume is only available
through KDE Connect's D-Bus object `mprisremote`, which is bound to a **media player** on the phone:

1. The widget asks the phone for its player list and selects a player (the one playing, otherwise the first).
2. It reads and writes the `volume` property (an integer, 0–100) of that player.
3. Moving the slider applies the value on the phone almost instantly.
4. The phone does **not** announce volume changes made on the phone itself, so while the panel is open
   the widget asks the phone for the current value every ~1.5 s (and once when the panel opens). Changes
   made with the phone's buttons therefore show up on the slider within a second or two. While you drag
   the slider, and for a few seconds afterwards, the widget never overwrites your value.
   Nothing is polled while the panel is closed.

### Important limitation

Android only exposes a volume through an **active media session**. If nothing on the phone has a media
session (no music, video, voice note... open in the notification shade), there is nothing to read or
write, and the slider shows **"—"** with the hint *"Play something on the phone"*. This is a KDE Connect
limitation, not a widget bug.

### Troubleshooting ("—" even though something is playing)

Play something on the phone and run:

```bash
busctl --user get-property org.kde.kdeconnect \
  /modules/kdeconnect/devices/$(kdeconnect-cli -a --id-only | head -1)/mprisremote \
  org.kde.kdeconnect.device.mprisremote playerList
```

- `as 0` → the phone is not exposing its media sessions. On the phone: enable **Notification access**
  for KDE Connect, enable the **Multimedia control receiver** plugin in the KDE Connect app, and exclude
  KDE Connect from battery optimisation (MIUI/Xiaomi and similar systems kill it in the background).
- A list of app names → the slider should work; restart plasmashell and try again.

## Settings

Right-click the widget → *Configure*. Pages:

| Page | What it controls |
| --- | --- |
| General | Panel width, corner radius, tile size, labels, behaviour after an action, compact (panel) icon options |
| Layout | Order, add and remove sections, sliders, tiles, bottom bar and header icons; 4 tile styles (Round / Wide / Round 17 / Wide 17) |
| Colours | Icon/text colours (normal and active), active tile and slider colour, inactive tile, slider track, background and opacity; 3 presets |
| KDE Connect | Which blocks the phone page shows and in what order; volume step |
| Clock & header | Clock and date format, typography (font, weight, italic, spacing, colour), battery percentage, low-battery threshold |
| Sound & brightness | Volume step, maximum volume, polling intervals, minimum brightness, brightness step, night light temperature, dark/light colour schemes |
| Media player | When the player card shows, skip mode, seek step, time display, art opacity |
| Notifications | Maximum shown (0 = show all), message text visibility, empty state style (Card with background, Without background, Hidden completely) |
| Tile options | Per-tile options |
| Buttons & power | Screenshot and recording mode, settings command, power action, confirmation for session actions |

## Project layout

```
kde_menu/
├── metadata.json
├── contents/
│   ├── config/            main.xml (settings schema), config.qml (settings pages)
│   └── ui/
│       ├── main.qml       the widget and the popup
│       ├── config*.qml    settings pages (including configNotifications.qml)
│       ├── components/    sliders, tiles, panels and the backends (NotificationsCard, Audio, KdeConnect, Power ...)
│       ├── js/            audio.js, kdeconnect.js (pure helper functions)
│       └── icons/         SVG icons (monochrome, tinted by the theme/colour settings)
```

Backends are plain QML items that run shell / D-Bus commands through `ShellRunner.qml` (the Plasma
`executable` data engine); no compiled plugin is needed.

## Changelog

### 2.5
- **Redesigned Notification System** inspired by `end-4/dots-hyprland` (Material You / M3 Expressive).
- Standalone full-width notification cards positioned below the control center and media player.
- Physics-based flat horizontal swipe-to-dismiss with real-time flick velocity detection and low threshold (~48px).
- Refined close (`×`) button (neutral, turns red on hover) and optional compact notifications mode and middle-click instant dismiss.
- Dedicated **Notifications** settings page in the configuration sidebar.
- Configurable empty state style: Card with background, clean without background, or completely hidden.
- Interactive "+ X more notifications" pill button with pointing-hand cursor and smooth expand/collapse.
- Fixed hover state issues: zero accidental dragging on hover.

### 2.4
- Slider icons (brightness, volume, microphone): removed the extra white icon that was drawn on top of the coloured one.
- New phone icon (`phone.svg`), replacing the solid black square. The file was renamed to avoid stale icon caches.
- Phone volume: a media player is now selected automatically before reading (without one KDE Connect returns 0); the playing player is preferred; shows "—" instead of 0% when unavailable.
- Phone volume sync: the current value is requested from the phone when the panel opens and every ~1.5 s while it is open, so changes made on the phone appear on the slider.

### 2.3
- Phone volume read/written through a media player on the phone; automatic device detection (no device ID in settings).

### 2.2
- Fixed overlapping slider icons; touchpad scrolling steps once per real notch; commands merged and sent one by one, `wpctl` fallback when `pactl` fails.
- Lighter on the system: no polling while the panel is closed, microphone queried only when something uses it, GPU layer removed from the window.
- KDE Connect discovery through D-Bus instead of spawning `kdeconnect-cli` each time.

### 2.1
- Fixed bottom bar, Colours page with presets and live preview, full KDE Connect page, sliders inside tiles, round/wide tiles for every tile, Night Light and Dark mode on the brightness page.

### 2.0
- Sound and microphone sliders, microphone-in-use indicator, Sound / Bluetooth / Power pages, network tiles, media player controls, system tray, 7-page settings with a Layout editor.
- Removed: Auto-rotate (no function on a desktop), the "This device" badge, the fixed dark button colour (now follows the theme).

## License

GPL-3.0-or-later (see `metadata.json`).
