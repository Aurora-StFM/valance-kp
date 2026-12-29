// SPDX-License-Identifier: GPL-3.0-or-later
//
// The popup: battery and a settings button on top, brightness and volume
// sliders, the audio outputs, a grid of toggle tiles and what's playing.
import QtQuick
import QtQuick.Layouts
import org.kde.kcmutils as KCMUtils
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents3
import org.kde.plasma.extras as PlasmaExtras
import org.kde.plasma.plasmoid
import org.kde.plasma.private.volume
import org.kde.plasma.networkmanagement as PlasmaNM
import org.kde.bluezqt as BluezQt
import org.kde.notificationmanager as NotificationManager

PlasmaExtras.Representation {
    id: full

    required property var services   // from main.qml
    required property var plasmoidItem

    // Three tiles a row, wide enough for their names.
    Layout.preferredWidth: Kirigami.Units.gridUnit * 26
    Layout.minimumWidth: Kirigami.Units.gridUnit * 22
    Layout.preferredHeight: content.implicitHeight + Kirigami.Units.largeSpacing * 2
    Layout.maximumHeight: Layout.preferredHeight

    collapseMarginsHint: true

    // CI checks for this line (debug output is off by default).
    Component.onCompleted: console.debug("Valance: popup ready")

    function openSettings(kcm: string): void {
        KCMUtils.KCMLauncher.openSystemSettings(kcm);
        full.plasmoidItem.expanded = false;
    }

    // ------------------------------------------------------------ audio

    // PulseAudio's 100 %, a fixed value (PA_VOLUME_NORM); avoids an API
    // that plasma-pa renamed.
    readonly property int normalVolume: 65536
    readonly property var sink: PreferredDevice.sink

    SinkModel { id: sinks }

    // ------------------------------------------------------------ network

    PlasmaNM.Handler { id: nmHandler }
    PlasmaNM.EnabledConnections { id: enabledConnections }

    readonly property bool airplane: PlasmaNM.Configuration.airplaneModeEnabled

    // ------------------------------------------------------------ do not disturb

    NotificationManager.Settings { id: notificationSettings }

    readonly property bool doNotDisturb: {
        const until = notificationSettings.notificationsInhibitedUntil;
        return (until && !isNaN(until) && until > new Date()) || notificationSettings.notificationsInhibitedByApplication;
    }

    function toggleDoNotDisturb(): void {
        if (doNotDisturb) {
            notificationSettings.notificationsInhibitedUntil = undefined;
            notificationSettings.revokeApplicationInhibitions();
        } else {
            const until = new Date();
            until.setFullYear(until.getFullYear() + 1); // "until turned off", like Plasma
            notificationSettings.notificationsInhibitedUntil = until;
        }
        notificationSettings.save();
    }

    // ------------------------------------------------------------ bluetooth

    readonly property bool bluetoothAvailable: BluezQt.Manager.bluetoothBlocked || BluezQt.Manager.adapters.length > 0

    function setBluetooth(on: bool): void {
        BluezQt.Manager.bluetoothBlocked = !on;
        BluezQt.Manager.adapters.forEach(adapter => { adapter.powered = on; });
    }

    // ------------------------------------------------------------ layout

    ColumnLayout {
        id: content
        // Packed at the top; any extra height stays empty below.
        anchors { left: parent.left; right: parent.right; top: parent.top; margins: Kirigami.Units.largeSpacing }
        spacing: Kirigami.Units.largeSpacing

        RowLayout {
            Layout.fillWidth: true
            Kirigami.Icon {
                visible: full.services.battery.present
                source: full.services.battery.iconName
                implicitWidth: Kirigami.Units.iconSizes.smallMedium
                implicitHeight: implicitWidth
            }
            PlasmaComponents3.Label {
                Layout.fillWidth: true
                text: full.services.battery.label
                font.weight: Font.DemiBold
            }
            PlasmaComponents3.ToolButton {
                icon.name: "configure"
                text: i18n("System Settings")
                display: PlasmaComponents3.AbstractButton.IconOnly
                onClicked: {
                    full.services.runner.run("systemsettings", null);
                    full.plasmoidItem.expanded = false;
                }
                PlasmaComponents3.ToolTip { text: parent.text }
            }
        }

        BigSlider {
            visible: full.services.brightness.available
            iconName: "brightness-high"
            value: full.services.brightness.ratio
            text: i18n("%1%", Math.round(value * 100))
            onMoved: value => full.services.brightness.setRatio(value)
        }

        BigSlider {
            visible: !!full.sink
            iconName: !full.sink || full.sink.muted ? "audio-volume-muted-symbolic" : "audio-volume-high-symbolic"
            dimmed: !!full.sink && full.sink.muted
            value: full.sink ? Math.min(1, full.sink.volume / full.normalVolume) : 0
            text: full.sink && full.sink.muted ? i18n("Muted") : i18n("%1%", Math.round(value * 100))
            onMoved: value => {
                if (full.sink) {
                    full.sink.volume = Math.round(value * full.normalVolume);
                    if (full.sink.muted && value > 0) {
                        full.sink.muted = false;
                    }
                }
            }
            onIconClicked: if (full.sink) full.sink.muted = !full.sink.muted
        }

        // Audio outputs, when there is more than one to choose from.
        Flow {
            Layout.fillWidth: true
            spacing: Kirigami.Units.smallSpacing
            visible: outputRepeater.count > 1
            Repeater {
                id: outputRepeater
                model: sinks
                delegate: PlasmaComponents3.Button {
                    required property var model
                    readonly property var device: model.PulseObject
                    visible: device && device.name !== "auto_null"
                    text: device ? (device.description || device.name) : ""
                    icon.name: device && device.default ? "checkmark" : "audio-speakers-symbolic"
                    checkable: true
                    checked: device ? device.default : false
                    onClicked: if (device) device.default = true
                }
            }
        }

        GridLayout {
            Layout.fillWidth: true
            columns: 3
            columnSpacing: Kirigami.Units.smallSpacing * 2
            rowSpacing: Kirigami.Units.smallSpacing * 2

            ToggleTile {
                visible: enabledConnections.wirelessHwEnabled
                iconName: enabledConnections.wirelessEnabled ? "network-wireless-on" : "network-wireless-off"
                text: i18n("Wi-Fi")
                subtitle: enabledConnections.wirelessEnabled ? i18n("On") : i18n("Off")
                checked: enabledConnections.wirelessEnabled
                onClicked: nmHandler.enableWireless(!checked)
                onPressAndHold: full.openSettings("kcm_networkmanagement")
            }
            ToggleTile {
                visible: full.bluetoothAvailable
                iconName: BluezQt.Manager.bluetoothOperational ? "network-bluetooth-symbolic" : "network-bluetooth-inactive-symbolic"
                text: i18n("Bluetooth")
                subtitle: {
                    const n = BluezQt.Manager.connectedDevices.length;
                    return !BluezQt.Manager.bluetoothOperational ? i18n("Off")
                         : n === 1 ? BluezQt.Manager.connectedDevices[0].name
                         : n > 1 ? i18np("%1 device", "%1 devices", n) : i18n("On");
                }
                checked: BluezQt.Manager.bluetoothOperational
                onClicked: full.setBluetooth(!checked)
                onPressAndHold: full.openSettings("kcm_bluetooth")
            }
            ToggleTile {
                iconName: full.airplane ? "network-flightmode-on" : "network-flightmode-off"
                text: i18n("Airplane mode")
                subtitle: full.airplane ? i18n("On") : i18n("Off")
                checked: full.airplane
                onClicked: {
                    const on = !full.airplane;
                    nmHandler.enableAirplaneMode(on);
                    PlasmaNM.Configuration.airplaneModeEnabled = on;
                }
                onPressAndHold: full.openSettings("kcm_networkmanagement")
            }
            ToggleTile {
                visible: full.services.rotation.available
                iconName: full.services.rotation.locked ? "rotation-locked-symbolic" : "rotation-allowed-symbolic"
                text: i18n("Rotation")
                subtitle: full.services.rotation.locked ? i18n("Locked") : i18n("Automatic")
                checked: full.services.rotation.locked
                onClicked: full.services.rotation.toggle()
                onPressAndHold: full.openSettings("kcm_kscreen")
            }
            ToggleTile {
                visible: full.services.keyboard.available
                iconName: "input-keyboard-virtual"
                text: i18n("Keyboard")
                subtitle: full.services.keyboard.enabled ? i18n("On-screen") : i18n("Off")
                checked: full.services.keyboard.enabled
                onClicked: full.services.keyboard.toggle()
                onPressAndHold: full.openSettings("kcm_virtualkeyboard")
            }
            ToggleTile {
                visible: full.services.power.available
                iconName: full.services.power.iconName
                text: i18n("Power")
                subtitle: full.services.power.label
                checked: full.services.power.active === "performance"
                onClicked: full.services.power.next()
                onPressAndHold: full.openSettings("kcm_powerdevilprofilesconfig")
            }
            ToggleTile {
                visible: full.services.nightLight.available
                iconName: full.services.nightLight.on ? "redshift-status-on" : "redshift-status-off"
                text: i18n("Night light")
                subtitle: !full.services.nightLight.on ? i18n("Suspended")
                        : full.services.nightLight.running ? i18n("Active") : i18n("Scheduled")
                checked: full.services.nightLight.on
                onClicked: full.services.nightLight.toggle()
                onPressAndHold: full.openSettings("kcm_nightlight")
            }
            ToggleTile {
                iconName: "weather-clear-night-symbolic"
                text: i18n("Dark mode")
                subtitle: full.services.darkMode.dark ? i18n("On") : i18n("Off")
                checked: full.services.darkMode.dark
                onClicked: full.services.darkMode.toggle()
                onPressAndHold: full.openSettings("kcm_colors")
            }
            ToggleTile {
                iconName: full.doNotDisturb ? "notifications-disabled-symbolic" : "notifications-symbolic"
                text: i18n("Do not disturb")
                subtitle: full.doNotDisturb ? i18n("On") : i18n("Off")
                checked: full.doNotDisturb
                onClicked: full.toggleDoNotDisturb()
                onPressAndHold: full.openSettings("kcm_notifications")
            }
            ToggleTile {
                iconName: "camera-photo-symbolic"
                text: i18n("Screenshot")
                subtitle: i18n("Region")
                onClicked: {
                    full.plasmoidItem.expanded = false;
                    screenshotDelay.start(); // let the popup close first
                }
                onPressAndHold: {
                    full.plasmoidItem.expanded = false;
                    full.services.runner.run("spectacle", null);
                }
            }
        }

        MediaCard {
            visible: full.services.media.available
            media: full.services.media
        }
    }

    Timer {
        id: screenshotDelay
        interval: 400
        onTriggered: full.services.runner.run("spectacle --region", null)
    }
}
