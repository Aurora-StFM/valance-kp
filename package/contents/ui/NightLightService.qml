// SPDX-License-Identifier: GPL-3.0-or-later
//
// KWin's night light. Like Plasma's own toggle, turning it off suspends
// it (an inhibition held by plasmashell) until turned on again here.
import QtQuick
import org.kde.plasma.workspace.dbus as DBus

Item {
    id: service

    property int cookie: 0

    // Shown when night light is set up in System Settings.
    readonly property bool available: Boolean(props.properties.available) && Boolean(props.properties.enabled)
    readonly property bool on: available && !Boolean(props.properties.inhibited)
    readonly property bool running: Boolean(props.properties.running)

    function toggle(): void {
        if (cookie !== 0) {
            call("uninhibit", [new DBus.uint32(cookie)], "u", null);
            cookie = 0;
        } else if (on) {
            call("inhibit", [], "", reply => { service.cookie = Number(reply.value); });
        }
    }

    function call(member, args, signature, done) {
        DBus.SessionBus.asyncCall({
            "service": "org.kde.KWin",
            "path": "/org/kde/KWin/NightLight",
            "iface": "org.kde.KWin.NightLight",
            "member": member,
            "arguments": args,
            "signature": signature,
        }, reply => { if (done) done(reply); props.updateAll(); }, () => props.updateAll());
    }

    DBus.Properties {
        id: props
        busType: DBus.BusType.Session
        service: "org.kde.KWin"
        path: "/org/kde/KWin/NightLight"
        iface: "org.kde.KWin.NightLight"
    }
}
