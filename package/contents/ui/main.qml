// SPDX-License-Identifier: GPL-3.0-or-later
//
// Valance: touch-friendly quick settings for Plasma. A panel icon opens a
// large popup with brightness and volume sliders, toggle tiles and media.
// Everything goes through Plasma's QML modules and D-Bus, so the widget is
// plain QML: the same package works on any architecture.
import QtQuick
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: root

    Plasmoid.icon: "preferences-system-symbolic"
    toolTipMainText: i18n("Quick settings")
    toolTipSubText: battery.label
    // Always the status icons in the panel, the popup on tap.
    preferredRepresentation: compactRepresentation
    Plasmoid.status: PlasmaCore.Types.ActiveStatus

    switchWidth: Kirigami.Units.gridUnit * 20
    switchHeight: Kirigami.Units.gridUnit * 20

    // Services, kept alive while the popup is closed (the panel tooltip
    // shows the battery).
    Runner { id: runner }
    BatteryService { id: battery }
    BrightnessService { id: brightness }
    PowerProfileService { id: power }
    KeyboardService { id: keyboard }
    NightLightService { id: nightLight }
    MediaService { id: media }
    RotationService {
        id: rotation
        runner: runner
        unlockedPolicy: Plasmoid.configuration.unlockedRotationPolicy
        onUnlockedPolicyRemembered: policy => Plasmoid.configuration.unlockedRotationPolicy = policy
    }
    DarkModeService {
        id: darkMode
        runner: runner
        lightScheme: Plasmoid.configuration.lightColorScheme
        darkScheme: Plasmoid.configuration.darkColorScheme
    }

    readonly property var services: ({
        "runner": runner, "battery": battery, "brightness": brightness, "power": power,
        "keyboard": keyboard, "nightLight": nightLight, "media": media,
        "rotation": rotation, "darkMode": darkMode,
    })

    // Things without change signals are read again each time the popup opens.
    onExpandedChanged: {
        if (root.expanded) {
            brightness.refresh();
            keyboard.refresh();
            rotation.refresh();
            darkMode.refresh();
            media.refresh();
        }
    }

    // Players come and go; look again now and then while the popup is open.
    Timer {
        interval: 4000
        repeat: true
        running: root.expanded
        onTriggered: media.refresh()
    }

    Component.onCompleted: console.debug("Valance: widget loaded")

    compactRepresentation: CompactRepresentation {
        services: root.services
        plasmoidItem: root
    }

    fullRepresentation: FullRepresentation {
        services: root.services
        plasmoidItem: root
    }
}
