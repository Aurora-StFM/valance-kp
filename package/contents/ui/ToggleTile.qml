// SPDX-License-Identifier: GPL-3.0-or-later
//
// A quick-settings tile: icon, name and state, accent-coloured when on.
// Tap to toggle; press and hold for the matching System Settings page.
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents3

Rectangle {
    id: tile

    property string iconName
    property string text
    property string subtitle
    property bool checked: false
    signal clicked()
    signal pressAndHold()

    Layout.fillWidth: true
    Layout.preferredWidth: 1 // equal columns
    implicitHeight: Kirigami.Units.gridUnit * 4.2
    radius: Kirigami.Units.gridUnit * 0.9
    color: checked ? Kirigami.Theme.highlightColor : Qt.alpha(Kirigami.Theme.textColor, 0.08)
    scale: area.pressed ? 0.95 : 1

    Behavior on color { ColorAnimation { duration: Kirigami.Units.shortDuration } }
    Behavior on scale { NumberAnimation { duration: Kirigami.Units.shortDuration } }

    readonly property color foreground: checked ? Kirigami.Theme.highlightedTextColor : Kirigami.Theme.textColor

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Kirigami.Units.largeSpacing
        spacing: Kirigami.Units.smallSpacing

        Kirigami.Icon {
            source: tile.iconName
            implicitWidth: Kirigami.Units.iconSizes.smallMedium
            implicitHeight: implicitWidth
            color: tile.foreground
            isMask: true
        }
        Item { Layout.fillHeight: true }
        PlasmaComponents3.Label {
            Layout.fillWidth: true
            text: tile.text
            font.weight: Font.DemiBold
            color: tile.foreground
            elide: Text.ElideRight
        }
        PlasmaComponents3.Label {
            Layout.fillWidth: true
            visible: text !== ""
            text: tile.subtitle
            font: Kirigami.Theme.smallFont
            color: tile.foreground
            opacity: 0.8
            elide: Text.ElideRight
        }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        pressAndHoldInterval: 500
        onClicked: tile.clicked()
        onPressAndHold: tile.pressAndHold()
    }
}
