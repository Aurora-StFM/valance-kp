// SPDX-License-Identifier: GPL-3.0-or-later
//
// Power profiles (power-profiles-daemon, or tuned-ppd on Fedora) through
// their D-Bus interface. The tile steps through the profiles on offer.
import QtQuick
import org.kde.plasma.workspace.dbus as DBus

Item {
    id: service

    readonly property string active: String(props.properties.ActiveProfile ?? "")
    readonly property var profiles: {
        const list = props.properties.Profiles;
        const names = [];
        if (list) {
            for (const entry of list) {
                if (entry.Profile !== undefined) {
                    names.push(String(entry.Profile));
                }
            }
        }
        // Low to high, whatever order the daemon uses.
        const order = ["power-saver", "balanced", "performance"];
        return names.sort((a, b) => order.indexOf(a) - order.indexOf(b));
    }
    readonly property bool available: active !== "" && profiles.length > 1

    readonly property string label: active === "power-saver" ? i18n("Power saver")
                                  : active === "performance" ? i18n("Performance")
                                  : active === "balanced" ? i18n("Balanced") : active
    readonly property string iconName: active === "power-saver" ? "battery-profile-powersave-symbolic"
                                     : active === "performance" ? "battery-profile-performance-symbolic"
                                     : "battery-profile-balanced-symbolic"

    function next(): void {
        if (!available) {
            return;
        }
        const i = profiles.indexOf(active);
        props.properties.ActiveProfile = profiles[(i + 1) % profiles.length];
    }

    DBus.Properties {
        id: props
        busType: DBus.BusType.System
        service: "org.freedesktop.UPower.PowerProfiles"
        path: "/org/freedesktop/UPower/PowerProfiles"
        iface: "org.freedesktop.UPower.PowerProfiles"
    }
}
