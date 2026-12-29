# Valance

Touch-friendly quick settings for KDE Plasma 6, for tablets and 2-in-1s,
in Plasma's own style. In the panel it shows the network, Bluetooth,
volume and battery status like the system tray (scroll on it for volume,
middle-click to mute); tap it for a popup with

- **brightness and volume** sliders (tap the speaker to mute), and the
  audio outputs to pick from;
- **toggles**: Wi-Fi, Bluetooth, airplane mode, rotation lock,
  on-screen keyboard, power profile, night light, dark mode, do not
  disturb and screenshot. Press and hold a toggle for its System Settings page;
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
parts installed: plasma-nm, plasma-pa, bluez-qt and PowerDevil. Some toggles
appear only when they can work:

| Toggle | Needs |
|---|---|
| Rotation | Plasma 6.7+ (kscreen-doctor's auto-rotate policy) and a screen that can rotate |
| Keyboard | an on-screen keyboard chosen in System Settings → Keyboard → Virtual Keyboard |
| Power | power-profiles-daemon or tuned-ppd |
| Night light | night light turned on in System Settings |
| Bluetooth, Wi-Fi | the hardware |

The dark mode toggle switches between Breeze Light and Breeze Dark; other
colour schemes can be set in the widget's settings (right-click → Configure).

## How it works

`package/contents/ui/` holds the widget: one small `*Service.qml` per
system service (D-Bus calls and properties), `SliderRow.qml` and
`QuickToggle.qml` for the controls, `CompactRepresentation.qml` for the
panel icons and `FullRepresentation.qml` for the popup.
See [AGENTS.md](AGENTS.md) for the facts behind the choices.

## Licence

GPL-3.0-or-later.
