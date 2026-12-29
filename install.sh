#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
#
# Installs (or updates) Valance for the current user, in
# ~/.local/share/plasma/plasmoids. No root needed, so it also works on
# atomic systems such as Bazzite and Kinoite.
#
#   ./install.sh            install or update
#   ./install.sh --remove   uninstall
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
id="io.github.aurora_stfm.valance"

if ! command -v kpackagetool6 >/dev/null; then
    echo "kpackagetool6 not found: this needs Plasma 6." >&2
    exit 1
fi

if [[ "${1:-}" == "--remove" ]]; then
    kpackagetool6 --type Plasma/Applet --remove "$id"
    echo "Removed. Remove the widget from your panel too, if it is still there."
    exit 0
fi

if kpackagetool6 --type Plasma/Applet --show "$id" >/dev/null 2>&1; then
    kpackagetool6 --type Plasma/Applet --upgrade "$here/package"
    echo "Updated. Restart Plasma to load the new version:"
    echo "  systemctl --user restart plasma-plasmashell"
else
    kpackagetool6 --type Plasma/Applet --install "$here/package"
    echo "Installed. Add it to a panel: right-click the panel > Add or Manage Widgets > search for Valance."
fi
