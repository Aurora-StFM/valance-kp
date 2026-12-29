// SPDX-License-Identifier: GPL-3.0-or-later
//
// The widget's settings: which colour schemes the dark mode tile switches
// between (the names in System Settings > Colours, without spaces, as
// plasma-apply-colorscheme --list-schemes shows them).
import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kcmutils as KCMUtils
import org.kde.kirigami as Kirigami

KCMUtils.SimpleKCM {
    property alias cfg_lightColorScheme: light.text
    property alias cfg_darkColorScheme: dark.text
    property string cfg_unlockedRotationPolicy
    property alias cfg_showBatteryPercent: showPercent.checked

    Kirigami.FormLayout {
        QQC2.CheckBox {
            id: showPercent
            Kirigami.FormData.label: i18n("Panel:")
            text: i18n("Show battery percentage")
        }
        QQC2.TextField {
            id: light
            Kirigami.FormData.label: i18n("Light colour scheme:")
        }
        QQC2.TextField {
            id: dark
            Kirigami.FormData.label: i18n("Dark colour scheme:")
        }
        QQC2.Label {
            text: i18n("Run plasma-apply-colorscheme --list-schemes to see the names.")
            font: Kirigami.Theme.smallFont
            opacity: 0.8
        }
    }
}
