// SPDX-License-Identifier: GPL-3.0-or-later
//
// The media player to show, over MPRIS on D-Bus: the one that is playing,
// or else the first one found.
import QtQuick
import org.kde.plasma.workspace.dbus as DBus

Item {
    id: svc

    property string player: ""
    readonly property bool available: player !== "" && title !== ""
    readonly property var playerProperties: playerLoader.item ? playerLoader.item.properties : null
    readonly property var metadata: playerProperties?.Metadata ?? ({})
    readonly property string title: String(metadata["xesam:title"] ?? "")
    readonly property string artist: {
        const a = metadata["xesam:artist"];
        return a ? (Array.isArray(a) ? a.join(", ") : String(a)) : "";
    }
    readonly property string artUrl: String(metadata["mpris:artUrl"] ?? "")
    readonly property bool playing: String(playerProperties?.PlaybackStatus ?? "") === "Playing"
    readonly property bool canGoNext: Boolean(playerProperties?.CanGoNext)
    readonly property bool canGoPrevious: Boolean(playerProperties?.CanGoPrevious)

    function command(member: string): void {
        if (player === "") {
            return;
        }
        DBus.SessionBus.asyncCall({
            "service": player,
            "path": "/org/mpris/MediaPlayer2",
            "iface": "org.mpris.MediaPlayer2.Player",
            "member": member,
        }, () => {}, () => {});
    }

    // Finds the players, then asks each whether it is playing.
    function refresh(): void {
        DBus.SessionBus.asyncCall({
            "service": "org.freedesktop.DBus",
            "path": "/org/freedesktop/DBus",
            "iface": "org.freedesktop.DBus",
            "member": "ListNames",
            // asyncCall takes both callbacks or neither.
        }, reply => {
            const players = (reply.value || []).map(String).filter(n => n.startsWith("org.mpris.MediaPlayer2."));
            if (players.length === 0) {
                svc.player = "";
                return;
            }
            let answered = 0, playingOne = "";
            for (const name of players) {
                DBus.SessionBus.asyncCall({
                    "service": name,
                    "path": "/org/mpris/MediaPlayer2",
                    "iface": "org.freedesktop.DBus.Properties",
                    "member": "Get",
                    "arguments": [new DBus.string("org.mpris.MediaPlayer2.Player"), new DBus.string("PlaybackStatus")],
                    "signature": "ss",
                }, status => {
                    if (String(status.value) === "Playing" && playingOne === "") {
                        playingOne = name;
                    }
                    if (++answered === players.length) {
                        svc.choose(players, playingOne);
                    }
                }, () => {
                    if (++answered === players.length) {
                        svc.choose(players, playingOne);
                    }
                });
            }
        }, () => { svc.player = ""; });
    }

    function choose(players, playingOne): void {
        if (playingOne !== "") {
            player = playingOne;
        } else if (players.indexOf(player) < 0) {
            player = players[0];
        }
    }

    Loader {
        id: playerLoader
        active: svc.player !== ""
        sourceComponent: DBus.Properties {
            busType: DBus.BusType.Session
            service: svc.player
            path: "/org/mpris/MediaPlayer2"
            iface: "org.mpris.MediaPlayer2.Player"
        }
    }
}
