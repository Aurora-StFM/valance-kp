// SPDX-License-Identifier: GPL-3.0-or-later
//
// KWin's on-screen keyboard switch. Plasma 6.6 and older have a boolean
// "enabled"; 6.7 replaced it with "mode" (0 never, 1 for touch, 2 always).
import QtQuick
import org.kde.plasma.workspace.dbus as DBus

Item {
    id: svc

    readonly property bool hasMode: props.properties.mode !== undefined
    readonly property bool available: Boolean(props.properties.available)
    // Not "enabled": that would hide Item.enabled.
    readonly property bool on: hasMode ? Number(props.properties.mode) !== 0
                                            : Boolean(props.properties.enabled)

    function toggle(): void {
        if (hasMode) {
            props.properties.mode = on ? 0 : 1; // on: show for touch input
        } else {
            props.properties.enabled = !on;
        }
        refreshSoon.restart();
    }

    function refresh(): void {
        props.updateAll();
    }

    DBus.Properties {
        id: props
        busType: DBus.BusType.Session
        service: "org.kde.KWin"
        path: "/VirtualKeyboard"
        iface: "org.kde.kwin.VirtualKeyboard"
    }

    // KWin announces changes with its own signals, not PropertiesChanged.
    DBus.SignalWatcher {
        busType: DBus.BusType.Session
        service: "org.kde.KWin"
        path: "/VirtualKeyboard"
        iface: "org.kde.kwin.VirtualKeyboard"
        function dbusenabledChanged() { props.updateAll(); }
        function dbusmodeChanged() { props.updateAll(); }
        function dbusavailableChanged() { props.updateAll(); }
    }

    Timer {
        id: refreshSoon
        interval: 300
        onTriggered: props.updateAll()
    }
}
