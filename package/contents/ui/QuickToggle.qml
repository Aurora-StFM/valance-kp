// SPDX-License-Identifier: GPL-3.0-or-later
//
// A quick-settings toggle drawn as a Plasma button (the theme's own frame,
// shown pressed when on), with the icon in the accent colour when on.
// Tap to toggle; press and hold for the matching System Settings page.
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents3

PlasmaComponents3.Button {
    id: toggle

    property string iconName
    property string subtitle

    Layout.fillWidth: true
    Layout.preferredWidth: 1 // equal columns
    implicitHeight: Kirigami.Units.gridUnit * 3.2
    checkable: false // the system decides; "checked" follows its state

    Accessible.description: subtitle

    contentItem: RowLayout {
        spacing: Kirigami.Units.smallSpacing * 2

        Kirigami.Icon {
            source: toggle.iconName
            implicitWidth: Kirigami.Units.iconSizes.smallMedium
            implicitHeight: implicitWidth
            color: toggle.checked ? Kirigami.Theme.highlightColor : Kirigami.Theme.textColor
            isMask: true
        }
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0
            PlasmaComponents3.Label {
                Layout.fillWidth: true
                text: toggle.text
                elide: Text.ElideRight
            }
            PlasmaComponents3.Label {
                Layout.fillWidth: true
                visible: text !== ""
                text: toggle.subtitle
                font: Kirigami.Theme.smallFont
                opacity: 0.7
                elide: Text.ElideRight
            }
        }
    }
}
