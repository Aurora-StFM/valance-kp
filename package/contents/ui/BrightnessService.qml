// SPDX-License-Identifier: GPL-3.0-or-later
//
// Screen brightness through PowerDevil's org.kde.ScreenBrightness
// (Plasma 6.2+): the first display it lists, normally the built-in one.
import QtQuick
import org.kde.plasma.workspace.dbus as DBus

Item {
    id: service

    readonly property string displayName: {
        const names = manager.properties.DisplaysDBusNames;
        return names && names.length > 0 ? String(names[0]) : "";
    }
    readonly property int maximum: Number(display.properties.MaxBrightness ?? 0)
    property int brightness: 0
    readonly property bool available: displayName !== "" && maximum > 0

    // 0..1, for the slider.
    readonly property real ratio: maximum > 0 ? brightness / maximum : 0

    function setRatio(value: real): void {
        if (!available) {
            return;
        }
        // Not quite off: a black screen can't be turned up by touch.
        const target = Math.max(1, Math.round(value * maximum));
        brightness = target;
        DBus.SessionBus.asyncCall({
            "service": "org.kde.ScreenBrightness",
            "path": "/org/kde/ScreenBrightness/" + displayName,
            "iface": "org.kde.ScreenBrightness.Display",
            "member": "SetBrightness",
            "arguments": [new DBus.int32(target), new DBus.uint32(1)], // 1: no on-screen indicator
            "signature": "iu",
        });
    }

    function refresh(): void {
        manager.updateAll();
        display.updateAll();
    }

    DBus.Properties {
        id: manager
        busType: DBus.BusType.Session
        service: "org.kde.ScreenBrightness"
        path: "/org/kde/ScreenBrightness"
        iface: "org.kde.ScreenBrightness"
    }

    DBus.Properties {
        id: display
        busType: DBus.BusType.Session
        service: service.displayName !== "" ? "org.kde.ScreenBrightness" : ""
        path: service.displayName !== "" ? "/org/kde/ScreenBrightness/" + service.displayName : "/"
        iface: "org.kde.ScreenBrightness.Display"
        onPropertyMapChanged: service.brightness = Number(properties.Brightness ?? 0)
    }

    Connections {
        target: display.properties
        function onValueChanged(key, value) {
            if (key === "Brightness") {
                service.brightness = Number(value);
            }
        }
    }

    // Changes from the brightness keys and other apps.
    DBus.SignalWatcher {
        busType: DBus.BusType.Session
        service: "org.kde.ScreenBrightness"
        path: "/org/kde/ScreenBrightness"
        iface: "org.kde.ScreenBrightness"

        function dbusBrightnessChanged(name, value, client, context) {
            if (String(name) === service.displayName) {
                service.brightness = Number(value);
            }
        }
    }
}
