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
            // No "signature": the module then looks the method up (D-Bus
            // introspection) and encodes plain values to match. A signature
            // describes all arguments as one value, so "iu" sent nothing.
            "arguments": [target, 1], // flags 1: no on-screen indicator
        });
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
            onPropertyMapChanged: svc.brightness = Number(properties.Brightness ?? 0)
        }
    }

    Connections {
        target: svc.displayProperties
        function onValueChanged(key, value) {
            if (key === "Brightness") {
                svc.brightness = Number(value);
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
            if (String(name) === svc.displayName) {
                svc.brightness = Number(value);
            }
        }
    }
}
