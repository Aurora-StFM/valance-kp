# Valance

Touch-friendly quick settings for KDE Plasma 6, for tablets and 2-in-1s:
a panel icon that opens a large popup with

- **brightness and volume** as big sliders you can drag anywhere (tap the
  speaker to mute), and the audio outputs to pick from;
- **toggle tiles**: Wi-Fi, Bluetooth, airplane mode, rotation lock,
  on-screen keyboard, power profile, night light, dark mode, do not
  disturb and screenshot. Press and hold a tile for its System Settings page;
- **battery** level and **what's playing**, with play/pause and skip.

It is plain QML: everything goes through Plasma's own QML modules and
D-Bus (PowerDevil's screen brightness, UPower, power-profiles-daemon,
NetworkManager, BlueZ, KWin, MPRIS). There is nothing to compile, so the
same package works on x86 and ARM, on Fedora KDE, Kinoite and Bazzite.

Made for the [Surface Pro X Fedora kit](https://github.com/Aurora-StFM/surface-pro-x-fedora),
but not tied to it.

## Installing

```bash
git clone https://github.com/Aurora-StFM/valance-kp.git
cd valance-kp
./install.sh
```

This installs into your home folder (`~/.local/share/plasma/plasmoids`), so
no root and no layering on atomic systems. Then right-click the panel →
**Add or Manage Widgets**, search for **Valance** and drag it onto the
panel. To update: `git pull && ./install.sh`, then
`systemctl --user restart plasma-plasmashell`. To remove:
`./install.sh --remove`.

## Requirements

Plasma 6.4 or newer (for its QML D-Bus module), with the usual Plasma
parts installed: plasma-nm, plasma-pa, bluez-qt and PowerDevil. Some tiles
appear only when they can work:

| Tile | Needs |
|---|---|
| Rotation | Plasma 6.7+ (kscreen-doctor's auto-rotate policy) and a screen that can rotate |
| Keyboard | an on-screen keyboard chosen in System Settings → Keyboard → Virtual Keyboard |
| Power | power-profiles-daemon or tuned-ppd |
| Night light | night light turned on in System Settings |
| Bluetooth, Wi-Fi | the hardware |

The dark mode tile switches between Breeze Light and Breeze Dark; other
colour schemes can be set in the widget's settings (right-click → Configure).

## How it works

`package/contents/ui/` holds the widget: one small `*Service.qml` per
system service (D-Bus calls and properties), `BigSlider.qml` and
`ToggleTile.qml` for the controls, `FullRepresentation.qml` for the popup.
See [AGENTS.md](AGENTS.md) for the facts behind the choices.

## Licence

GPL-3.0-or-later.
