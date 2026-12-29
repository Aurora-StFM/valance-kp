// SPDX-License-Identifier: GPL-3.0-or-later
//
// Rotation lock: the built-in screen's auto-rotate policy, set with
// kscreen-doctor. kscreen-doctor can only do this from Plasma 6.7; on older
// Plasma (or a screen that can't rotate) the tile stays hidden.
import QtQuick

Item {
    id: service

    required property Runner runner
    // The policy to go back to when unlocking (saved in the widget's settings).
    property string unlockedPolicy: "always"
    signal unlockedPolicyRemembered(string policy)

    property string output: ""
    property string policy: ""
    readonly property bool available: output !== "" && policy !== ""
    readonly property bool locked: policy === "never"

    function refresh(): void {
        runner.run("kscreen-doctor -o", (code, stdout) => {
            const text = stdout.replace(/\x1b\[[0-9;]*m/g, "");
            let current = "", found = "", foundPolicy = "", internal = false;
            for (const line of text.split("\n")) {
                const header = line.match(/^Output:\s+\S+\s+(\S+)/);
                if (header) {
                    current = header[1];
                    internal = /^(eDP|LVDS|DSI)/.test(current);
                    continue;
                }
                if (/^\s+Panel\s*$/.test(line)) {
                    internal = true;
                }
                const p = line.match(/Auto Rotate Policy:\s*(never|inTabletMode|always)/);
                if (p && current !== "" && (found === "" || internal)) {
                    found = current;
                    foundPolicy = p[1];
                }
            }
            service.output = found;
            service.policy = foundPolicy;
        });
    }

    function toggle(): void {
        if (!available) {
            return;
        }
        let target = "never";
        if (locked) {
            target = unlockedPolicy === "never" ? "always" : unlockedPolicy;
        } else {
            unlockedPolicyRemembered(policy);
        }
        policy = target;
        runner.run("kscreen-doctor output." + output + ".autoRotatePolicy." + target, () => refresh());
    }
}
