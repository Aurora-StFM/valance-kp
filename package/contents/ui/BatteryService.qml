// SPDX-License-Identifier: GPL-3.0-or-later
//
// The battery as UPower sums it up (its DisplayDevice).
import QtQuick
import org.kde.plasma.workspace.dbus as DBus

Item {
    id: svc

    readonly property bool present: Boolean(props.properties.IsPresent)
    readonly property int percent: Math.round(Number(props.properties.Percentage ?? 0))
    // UPower states: 1 charging, 2 discharging, 4 fully charged, 5 pending charge.
    readonly property int upowerState: Number(props.properties.State ?? 0) // not "state": Item has one
    readonly property bool charging: upowerState === 1 || upowerState === 4 || upowerState === 5

    readonly property string iconName: {
        const level = Math.min(100, Math.round(percent / 10) * 10);
        const padded = level < 100 ? ("0" + level).slice(-3) : "100";
        return "battery-" + padded + (charging ? "-charging" : "");
    }

    readonly property string label: {
        if (!present) {
            return "";
        }
        if (upowerState === 4) {
            return i18n("%1% · Fully charged", percent);
        }
        return charging ? i18n("%1% · Charging", percent) : i18n("%1%", percent);
    }

    DBus.Properties {
        id: props
        busType: DBus.BusType.System
        service: "org.freedesktop.UPower"
        path: "/org/freedesktop/UPower/devices/DisplayDevice"
        iface: "org.freedesktop.UPower.Device"
    }
}
