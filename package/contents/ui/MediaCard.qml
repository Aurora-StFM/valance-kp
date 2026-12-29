// SPDX-License-Identifier: GPL-3.0-or-later
//
// What's playing, with previous, play/pause and next.
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents3

Rectangle {
    id: card

    required property MediaService media

    Layout.fillWidth: true
    implicitHeight: Kirigami.Units.gridUnit * 4.2
    radius: Kirigami.Units.gridUnit * 0.9
    color: Qt.alpha(Kirigami.Theme.textColor, 0.08)

    RowLayout {
        anchors.fill: parent
        anchors.margins: Kirigami.Units.largeSpacing
        spacing: Kirigami.Units.largeSpacing

        Rectangle {
            Layout.preferredWidth: parent.height
            Layout.preferredHeight: parent.height
            radius: Kirigami.Units.gridUnit * 0.5
            color: Qt.alpha(Kirigami.Theme.textColor, 0.1)
            clip: true
            Image {
                id: art
                anchors.fill: parent
                source: card.media.artUrl
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                sourceSize: Qt.size(width * 2, height * 2)
            }
            Kirigami.Icon {
                anchors.centerIn: parent
                visible: art.status !== Image.Ready
                source: "media-default-album"
                width: Kirigami.Units.iconSizes.medium
                height: width
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0
            PlasmaComponents3.Label {
                Layout.fillWidth: true
                text: card.media.title
                font.weight: Font.DemiBold
                elide: Text.ElideRight
            }
            PlasmaComponents3.Label {
                Layout.fillWidth: true
                visible: text !== ""
                text: card.media.artist
                opacity: 0.8
                elide: Text.ElideRight
            }
        }

        PlasmaComponents3.ToolButton {
            icon.name: "media-skip-backward"
            enabled: card.media.canGoPrevious
            display: PlasmaComponents3.AbstractButton.IconOnly
            text: i18n("Previous")
            icon.width: Kirigami.Units.iconSizes.medium
            icon.height: Kirigami.Units.iconSizes.medium
            onClicked: card.media.command("Previous")
        }
        PlasmaComponents3.ToolButton {
            icon.name: card.media.playing ? "media-playback-pause" : "media-playback-start"
            display: PlasmaComponents3.AbstractButton.IconOnly
            text: card.media.playing ? i18n("Pause") : i18n("Play")
            icon.width: Kirigami.Units.iconSizes.medium
            icon.height: Kirigami.Units.iconSizes.medium
            onClicked: card.media.command("PlayPause")
        }
        PlasmaComponents3.ToolButton {
            icon.name: "media-skip-forward"
            enabled: card.media.canGoNext
            display: PlasmaComponents3.AbstractButton.IconOnly
            text: i18n("Next")
            icon.width: Kirigami.Units.iconSizes.medium
            icon.height: Kirigami.Units.iconSizes.medium
            onClicked: card.media.command("Next")
        }
    }
}
