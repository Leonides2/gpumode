// SPDX-FileCopyrightText: 2026 diegodev9 (original author)
// SPDX-FileCopyrightText: 2026 Leonides2
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.kquickcontrols as KQC
import org.kde.kcmutils as KCM

// Values go through cfg_* properties so Plasma's Apply/Cancel/Defaults work.
KCM.SimpleKCM {
    id: page

    property alias cfg_compactShowTemp: showTemp.checked
    property bool cfg_compactShowTempDefault
    property string cfg_gpuCool
    property string cfg_gpuCoolDefault
    property string cfg_gpuWarm
    property string cfg_gpuWarmDefault
    property string cfg_gpuHot
    property string cfg_gpuHotDefault
    property string cfg_cpuCool
    property string cfg_cpuCoolDefault
    property string cfg_cpuWarm
    property string cfg_cpuWarmDefault
    property string cfg_cpuHot
    property string cfg_cpuHotDefault

    Kirigami.FormLayout {
        QQC2.CheckBox {
            id: showTemp
            Kirigami.FormData.label: i18n("In a panel:")
            text: i18n("Show GPU temperature next to the icon")
        }

        Item {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: i18n("Temperature colors")
        }

        KQC.ColorButton {
            Kirigami.FormData.label: i18n("GPU cool (< 50 °C):")
            color: page.cfg_gpuCool
            onAccepted: c => page.cfg_gpuCool = c.toString()
        }

        KQC.ColorButton {
            Kirigami.FormData.label: i18n("GPU warm (50–70 °C):")
            color: page.cfg_gpuWarm
            onAccepted: c => page.cfg_gpuWarm = c.toString()
        }

        KQC.ColorButton {
            Kirigami.FormData.label: i18n("GPU hot (≥ 70 °C):")
            color: page.cfg_gpuHot
            onAccepted: c => page.cfg_gpuHot = c.toString()
        }

        Item {
            Kirigami.FormData.isSection: true
        }

        KQC.ColorButton {
            Kirigami.FormData.label: i18n("CPU cool (< 50 °C):")
            color: page.cfg_cpuCool
            onAccepted: c => page.cfg_cpuCool = c.toString()
        }

        KQC.ColorButton {
            Kirigami.FormData.label: i18n("CPU warm (50–70 °C):")
            color: page.cfg_cpuWarm
            onAccepted: c => page.cfg_cpuWarm = c.toString()
        }

        KQC.ColorButton {
            Kirigami.FormData.label: i18n("CPU hot (≥ 70 °C):")
            color: page.cfg_cpuHot
            onAccepted: c => page.cfg_cpuHot = c.toString()
        }
    }
}
