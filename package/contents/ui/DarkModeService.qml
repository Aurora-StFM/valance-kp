// SPDX-License-Identifier: GPL-3.0-or-later
//
// Dark mode: switches between two colour schemes (Breeze Light and Breeze
// Dark unless changed in the widget's settings) with plasma-apply-colorscheme.
import QtQuick

Item {
    id: service

    required property Runner runner
    property string lightScheme: "BreezeLight"
    property string darkScheme: "BreezeDark"

    property string current: ""
    readonly property bool dark: current === darkScheme || (current !== lightScheme && /dark/i.test(current))

    function refresh(): void {
        runner.run("kreadconfig6 --file kdeglobals --group General --key ColorScheme --default BreezeLight",
                   (code, stdout) => { service.current = stdout.trim(); });
    }

    function toggle(): void {
        const target = dark ? lightScheme : darkScheme;
        current = target;
        runner.run("plasma-apply-colorscheme " + target, () => refresh());
    }
}
