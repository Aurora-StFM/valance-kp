// SPDX-License-Identifier: GPL-3.0-or-later
//
// Runs a command and hands its output to a callback, through Plasma's
// "executable" data engine (for tools without a D-Bus interface:
// kscreen-doctor, plasma-apply-colorscheme, spectacle).
import QtQuick
import org.kde.plasma.plasma5support as P5Support

P5Support.DataSource {
    id: runner

    property var callbacks: ({})

    function run(command: string, callback): void {
        if (callback) {
            callbacks[command] = callback;
        }
        connectSource(command);
    }

    engine: "executable"
    connectedSources: []

    onNewData: (source, data) => {
        const callback = callbacks[source];
        delete callbacks[source];
        disconnectSource(source);
        if (callback) {
            callback(data["exit code"], data.stdout || "", data.stderr || "");
        }
    }
}
