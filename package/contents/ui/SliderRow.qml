// SPDX-License-Identifier: GPL-3.0-or-later
//
// A Plasma slider row, like the volume widget's: an icon button (mute),
// the slider, and the value. Taller than usual so it is easy to touch.
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents3

RowLayout {
    id: row

    property real value: 0      // 0..1, from the system
    property string iconName
    property string iconText    // for screen readers and the tooltip
    property string text        // shown on the right, e.g. "65%"
    signal moved(real value)
    signal iconClicked()

    Layout.fillWidth: true
    spacing: Kirigami.Units.smallSpacing

    PlasmaComponents3.ToolButton {
        icon.name: row.iconName
        icon.width: Kirigami.Units.iconSizes.smallMedium
        icon.height: Kirigami.Units.iconSizes.smallMedium
        text: row.iconText
        display: PlasmaComponents3.AbstractButton.IconOnly
        Layout.preferredWidth: Kirigami.Units.gridUnit * 2.5
        Layout.preferredHeight: Kirigami.Units.gridUnit * 2.5
        onClicked: row.iconClicked()
        PlasmaComponents3.ToolTip { text: parent.text }
    }

    PlasmaComponents3.Slider {
        id: slider
        Layout.fillWidth: true
        Layout.preferredHeight: Kirigami.Units.gridUnit * 2.5
        from: 0
        to: 1
        // Follow the system, except while a finger is on it.
        Binding on value {
            when: !slider.pressed
            value: row.value
            restoreMode: Binding.RestoreNone
        }
        onMoved: row.moved(value)
    }

    PlasmaComponents3.Label {
        text: row.text
        horizontalAlignment: Text.AlignRight
        Layout.preferredWidth: widthOf100.width + Kirigami.Units.smallSpacing
        TextMetrics { id: widthOf100; text: "100%" }
    }
}
