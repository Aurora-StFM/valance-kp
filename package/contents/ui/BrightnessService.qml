// SPDX-License-Identifier: GPL-3.0-or-later
//
// Screen brightness through PowerDevil's org.kde.ScreenBrightness
// (Plasma 6.2+): the first display it lists, normally the built-in one.
import QtQuick
import org.kde.plasma.workspace.dbus as DBus

Item {
    id: svc

    readonly property string displayName: {
        const names = manager.properties.DisplaysDBusNames;
        return names && names.length > 0 ? String(names[0]) : "";
    }
    readonly property var displayProperties: displayLoader.item ? displayLoader.item.properties : null
    readonly property int maximum: Number(displayProperties?.MaxBrightness ?? 0)
    // PowerDevil's value, followed directly: the property map fills in
    // after an asynchronous GetAll, and gives no change signal for that.
    readonly property int systemBrightness: Number(displayProperties?.Brightness ?? 0)
    // What the user just set, shown until PowerDevil reports it.
    property int requested: -1
    readonly property int brightness: requested >= 0 ? requested : systemBrightness
    onSystemBrightnessChanged: requested = -1
    readonly property bool available: displayName !== "" && maximum > 0

    // 0..1, for the slider.
    readonly property real ratio: maximum > 0 ? brightness / maximum : 0

    function setRatio(value: real): void {
        if (!available) {
            return;
        }
        // Not quite off: a black screen can't be turned up by touch.
        const target = Math.max(1, Math.round(value * maximum));
        requested = target;
        settle.restart();
        DBus.SessionBus.asyncCall({
            "service": "org.kde.ScreenBrightness",
            "path": "/org/kde/ScreenBrightness/" + displayName,
            "iface": "org.kde.ScreenBrightness.Display",
            "member": "SetBrightness",
            // No "signature": the module then looks the method up (D-Bus
            // introspection) and encodes plain values to match. A signature
            // describes all arguments as one value, so "iu" sent nothing.
            "arguments": [target, 1], // flags 1: no on-screen indicator
        }, () => displayLoader.item?.updateAll(), () => displayLoader.item?.updateAll());
    }

    function refresh(): void {
        manager.updateAll();
        displayLoader.item?.updateAll();
    }

    DBus.Properties {
        id: manager
        busType: DBus.BusType.Session
        service: "org.kde.ScreenBrightness"
        path: "/org/kde/ScreenBrightness"
        iface: "org.kde.ScreenBrightness"
    }

    // Created once PowerDevil has named a display.
    Loader {
        id: displayLoader
        active: svc.displayName !== ""
        sourceComponent: DBus.Properties {
            busType: DBus.BusType.Session
            service: "org.kde.ScreenBrightness"
            path: "/org/kde/ScreenBrightness/" + svc.displayName
            iface: "org.kde.ScreenBrightness.Display"
        }
    }

    // If PowerDevil never reports back (it was already at that value),
    // go back to its value.
    Timer {
        id: settle
        interval: 1500
        onTriggered: svc.requested = -1
    }

    // Changes from the brightness keys and other apps.
    DBus.SignalWatcher {
        busType: DBus.BusType.Session
        service: "org.kde.ScreenBrightness"
        path: "/org/kde/ScreenBrightness"
        iface: "org.kde.ScreenBrightness"

        // Read the value again; the display object may not announce it.
        function dbusBrightnessChanged(name, value, client, context) {
            if (String(name) === svc.displayName) {
                displayLoader.item?.updateAll();
            }
        }
    }
}
