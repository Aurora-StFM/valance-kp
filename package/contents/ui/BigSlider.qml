// SPDX-License-Identifier: GPL-3.0-or-later
//
// A large slider for touch: a rounded bar that fills with the accent colour.
// Drag anywhere on it; the icon on the left is its own button (mute).
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents3

Item {
    id: slider

    property real value: 0          // 0..1
    property string iconName
    property string text            // shown on the right, e.g. "65%"
    property bool dimmed: false     // muted
    signal moved(real value)
    signal iconClicked()

    implicitHeight: Kirigami.Units.gridUnit * 3
    Layout.fillWidth: true

    readonly property real radius: height / 2

    Rectangle {
        id: track
        anchors.fill: parent
        radius: slider.radius
        color: Qt.alpha(Kirigami.Theme.textColor, 0.10)
        clip: true

        Rectangle {
            id: fill
            anchors { left: parent.left; top: parent.top; bottom: parent.bottom }
            // Never narrower than the round end, so the icon stays inside it.
            width: Math.max(slider.height, parent.width * slider.value)
            radius: slider.radius
            color: slider.dimmed ? Qt.alpha(Kirigami.Theme.textColor, 0.35) : Kirigami.Theme.highlightColor
            Behavior on width {
                enabled: !dragArea.pressed
                NumberAnimation { duration: Kirigami.Units.shortDuration }
            }
        }
    }

    MouseArea {
        id: dragArea
        anchors.fill: parent
        anchors.leftMargin: iconButton.width
        preventStealing: true
        function update(mouseX) {
            const x = mouseX + iconButton.width;
            slider.moved(Math.max(0, Math.min(1, x / slider.width)));
        }
        onPressed: mouse => update(mouse.x)
        onPositionChanged: mouse => { if (pressed) update(mouse.x); }
    }

    MouseArea {
        id: iconButton
        anchors { left: parent.left; top: parent.top; bottom: parent.bottom }
        width: slider.height
        onClicked: slider.iconClicked()

        Kirigami.Icon {
            anchors.centerIn: parent
            width: Kirigami.Units.iconSizes.smallMedium
            height: width
            source: slider.iconName
            // The icon always sits on the fill.
            color: slider.dimmed ? Kirigami.Theme.textColor : Kirigami.Theme.highlightedTextColor
            isMask: true
        }
    }

    PlasmaComponents3.Label {
        anchors { right: parent.right; rightMargin: Kirigami.Units.gridUnit; verticalCenter: parent.verticalCenter }
        text: slider.text
        font.weight: Font.DemiBold
        // Readable on both the fill and the empty track.
        color: fill.width > slider.width - width - Kirigami.Units.gridUnit * 1.5
               ? Kirigami.Theme.highlightedTextColor : Kirigami.Theme.textColor
    }
}
