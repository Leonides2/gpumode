// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami
import org.kde.kquickcontrols as KQC
import org.kde.plasma.plasmoid 2.0

Kirigami.FormLayout {
    id: page

    PlasmaComponents.Label {
        Kirigami.FormData.isSection: true
        text: i18n("Colores por temperatura")
    }

    KQC.ColorButton {
        id: gpuCool
        Kirigami.FormData.label: i18n("GPU fría (< 50 °C):")
        Component.onCompleted: color = Plasmoid.configuration.gpuCool
        onColorChanged: Plasmoid.configuration.gpuCool = color
    }

    KQC.ColorButton {
        id: gpuWarm
        Kirigami.FormData.label: i18n("GPU templada (50–70 °C):")
        Component.onCompleted: color = Plasmoid.configuration.gpuWarm
        onColorChanged: Plasmoid.configuration.gpuWarm = color
    }

    KQC.ColorButton {
        id: gpuHot
        Kirigami.FormData.label: i18n("GPU caliente (≥ 70 °C):")
        Component.onCompleted: color = Plasmoid.configuration.gpuHot
        onColorChanged: Plasmoid.configuration.gpuHot = color
    }

    Item {
        Kirigami.FormData.isSection: true
    }

    KQC.ColorButton {
        id: cpuCool
        Kirigami.FormData.label: i18n("CPU fría (< 50 °C):")
        Component.onCompleted: color = Plasmoid.configuration.cpuCool
        onColorChanged: Plasmoid.configuration.cpuCool = color
    }

    KQC.ColorButton {
        id: cpuWarm
        Kirigami.FormData.label: i18n("CPU templada (50–70 °C):")
        Component.onCompleted: color = Plasmoid.configuration.cpuWarm
        onColorChanged: Plasmoid.configuration.cpuWarm = color
    }

    KQC.ColorButton {
        id: cpuHot
        Kirigami.FormData.label: i18n("CPU caliente (≥ 70 °C):")
        Component.onCompleted: color = Plasmoid.configuration.cpuHot
        onColorChanged: Plasmoid.configuration.cpuHot = color
    }
}
