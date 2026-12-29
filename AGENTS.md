# AGENTS.md

Guidance for AI coding agents (and humans) working on Valance.

## What this is

A Plasma 6 widget (plasmoid) with touch-friendly quick settings. It must
stay **plain QML** (no compiled plugin), so one package runs on the
maintainer's Surface Pro X (Fedora, aarch64) and ASUS ProArt PX13
(Bazzite, x86_64) and installs per user on atomic systems.

## Facts behind the design (checked Dec 2026)

- Plasma's private QML plugins change between releases, so system services
  are reached over D-Bus with `org.kde.plasma.workspace.dbus` (complete,
  with `Properties` and `SignalWatcher`, since Plasma 6.4). Signal handlers
  are named `dbus<SignalName>`; writing `Properties.properties.X` sends a
  D-Bus `Set`.
- Public or long-stable QML modules are used directly: `org.kde.bluezqt`,
  `org.kde.notificationmanager` (do not disturb, as Plasma's notification
  widget does it), `org.kde.plasma.networkmanagement` (Wi-Fi, airplane mode,
  shared with Plasma's network widget) and `org.kde.plasma.private.volume`
  (`PreferredDevice.sink`, `SinkModel`, `PulseObject.default`: same in
  6.4-6.8). Its volume constant was renamed (`PulseAudio.NormalVolume` →
  `VolumeInfo.normalVolume` after 6.8), so Valance uses 65536 (PA_VOLUME_NORM).
- KWin's virtual keyboard D-Bus property `enabled` (≤ 6.6) became `mode`
  (6.7+: 0 never, 1 touch, 2 always). `KeyboardService.qml` handles both.
- kscreen-doctor can set `autoRotatePolicy` only from Plasma 6.7; there is
  no other non-compiled way to lock rotation.
- Night light: `inhibit`/`uninhibit` on `org.kde.KWin.NightLight`, like
  Plasma's own toggle (the newer `activateManual` is main-branch only).
- Calls with arguments: leave out `signature`. The module then
  introspects the method and encodes plain JS values to match. A given
  `signature` describes the whole argument list as one value (several
  arguments need a struct, "(iu)"), so "iu" sent a call with no arguments,
  and wrapped values like `new DBus.int32(x)` are not converted either.
  `asyncCall` takes both callbacks (resolve, reject) or neither.
- Brightness: `org.kde.ScreenBrightness` (PowerDevil, Plasma 6.2+),
  `SetBrightness(value, 1)` to skip the on-screen indicator.

## Testing

The widget needs a Plasma session to run. CI (`.github/workflows/check.yml`)
parses every QML file with `qmlformat`, loads the widget in
`plasmoidviewer` on Fedora under Xvfb, fails on QML errors and uploads a
screenshot. Hand the maintainer exact commands for anything else.

## Conventions

- Author commits as the maintainer:
  `Aurora-StFM <84717132+Aurora-StFM@users.noreply.github.com>`, with a
  `Co-Authored-By:` trailer for the agent. Push directly to `main`.
- Bump `Version` in `package/metadata.json` for user-visible changes.
- Explain what a change does and why; the maintainer is learning through
  these projects.
