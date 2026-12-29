// SPDX-License-Identifier: GPL-3.0-or-later
//
// What sits in the panel, like the system tray's status icons: network,
// Bluetooth (when on), volume and battery with its percentage. Tap to open
// the popup; scroll to change the volume. Stacks vertically in side panels.
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents3
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid
import org.kde.plasma.private.volume
import org.kde.plasma.networkmanagement as PlasmaNM
import org.kde.bluezqt as BluezQt

MouseArea {
    id: compact

    required property var services
    required property var plasmoidItem

    readonly property bool vertical: Plasmoid.formFactor === PlasmaCore.Types.Vertical
    // Icons sized like the system tray's for the panel's thickness.
    readonly property int iconSize: Kirigami.Units.iconSizes.roundedIconSize(
        Math.min(Kirigami.Units.iconSizes.medium, (vertical ? width : height) * 0.7))

    Layout.minimumWidth: vertical ? 0 : icons.implicitWidth + Kirigami.Units.smallSpacing * 2
    Layout.minimumHeight: vertical ? icons.implicitHeight + Kirigami.Units.smallSpacing * 2 : 0
    Layout.preferredWidth: Layout.minimumWidth
    Layout.preferredHeight: Layout.minimumHeight

    hoverEnabled: true
    acceptedButtons: Qt.LeftButton | Qt.MiddleButton

    property bool wasExpanded: false
    onPressed: wasExpanded = plasmoidItem.expanded
    onClicked: mouse => {
        if (mouse.button === Qt.MiddleButton) {
            if (sink) sink.muted = !sink.muted;
        } else {
            plasmoidItem.expanded = !wasExpanded;
        }
    }

    // ------------------------------------------------------------ audio

    readonly property int normalVolume: 65536 // PulseAudio's 100 %
    readonly property var sink: PreferredDevice.sink
    readonly property string volumeIcon: {
        if (!sink || sink.muted) return "audio-volume-muted-symbolic";
        const p = sink.volume / normalVolume;
        return p <= 0 ? "audio-volume-muted-symbolic" : p < 0.34 ? "audio-volume-low-symbolic"
             : p < 0.67 ? "audio-volume-medium-symbolic" : "audio-volume-high-symbolic";
    }

    // Scrolling: 5 % per notch, up to 100 %.
    property int wheelDelta: 0
    onWheel: wheel => {
        if (!sink) return;
        wheelDelta += wheel.angleDelta.y || wheel.angleDelta.x;
        const steps = Math.trunc(wheelDelta / 120);
        if (steps === 0) return;
        wheelDelta -= steps * 120;
        const v = Math.max(0, Math.min(normalVolume, sink.volume + steps * normalVolume / 20));
        sink.volume = Math.round(v);
        if (sink.muted && v > 0) sink.muted = false;
    }

    // ------------------------------------------------------------ network

    PlasmaNM.ConnectionIcon { id: connectionIcon }

    // ------------------------------------------------------------ icons

    GridLayout {
        id: icons
        anchors.centerIn: parent
        flow: compact.vertical ? GridLayout.TopToBottom : GridLayout.LeftToRight
        rowSpacing: Kirigami.Units.smallSpacing
        columnSpacing: Kirigami.Units.smallSpacing

        Kirigami.Icon {
            source: connectionIcon.connectionIcon + "-symbolic"
            implicitWidth: compact.iconSize
            implicitHeight: compact.iconSize
            active: compact.containsMouse
        }
        Kirigami.Icon {
            visible: BluezQt.Manager.bluetoothOperational
            source: BluezQt.Manager.connectedDevices.length > 0 ? "network-bluetooth-activated-symbolic" : "network-bluetooth-symbolic"
            implicitWidth: compact.iconSize
            implicitHeight: compact.iconSize
            active: compact.containsMouse
        }
        Kirigami.Icon {
            visible: !!compact.sink
            source: compact.volumeIcon
            implicitWidth: compact.iconSize
            implicitHeight: compact.iconSize
            active: compact.containsMouse
        }
        Kirigami.Icon {
            visible: compact.services.battery.present
            source: compact.services.battery.iconName
            implicitWidth: compact.iconSize
            implicitHeight: compact.iconSize
            active: compact.containsMouse
        }
        PlasmaComponents3.Label {
            visible: compact.services.battery.present && Plasmoid.configuration.showBatteryPercent
            text: i18n("%1%", compact.services.battery.percent)
            Layout.alignment: Qt.AlignCenter
            // Small enough to fit under the icons in a side panel.
            font.pixelSize: compact.vertical ? Math.max(Kirigami.Theme.smallFont.pixelSize, compact.width / 4)
                                             : Kirigami.Theme.defaultFont.pixelSize
        }
    }
}
