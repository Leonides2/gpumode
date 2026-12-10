// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.plasma5support as P5Support
import org.kde.plasma.plasmoid 2.0

PlasmoidItem {
    id: root

    Plasmoid.backgroundHints: PlasmaCore.Types.DefaultBackground
    toolTipMainText: i18n("GPU Mode")
    toolTipSubText: root.mode.toUpperCase() + " · " + root.sclkText + " MHz · "
                    + root.pwrText + " W · GPU " + root.gpuTempText + "° · CPU "
                    + root.cpuTempText + "°"

    property string mode: "?"
    property string sclkText: "--"
    property string sclkMaxText: "1450"
    property string pwrText: "--"
    property string gpuTempText: "--"
    property string cpuTempText: "--"
    property bool available: true
    property bool writable: false
    property string helper: ""
    property bool applying: false

    readonly property bool canSwitch: root.writable || root.helper !== ""
    readonly property string scripts: String(Qt.resolvedUrl(".")).replace(/^file:\/\//, "") + "../scripts/"

    // The executable data engine only runs a command when its source is
    // created, so every poll connects a fresh source with a unique name.
    property string statusCmd: ""
    property string applyCmd: ""
    property int tick: 0
    property bool restored: false

    function modeIcon() {
        switch (root.mode) {
        case "idle":
            return "tree-full"
        case "eco2":
            return "tree-sparse"
        case "eco":
            return "tree-bare"
        case "perf":
            return "flame-small"
        case "max":
            return "flame-big"
        default:
            return "tree-full"
        }
    }

    function tempColor(text, cool, warm, hot) {
        const t = Number(text)
        if (isNaN(t))
            return PlasmaCore.Theme.disabledTextColor
        if (t >= 70)
            return hot
        if (t >= 50)
            return warm
        return cool
    }

    function gpuColor() {
        return tempColor(root.gpuTempText, Plasmoid.configuration.gpuCool,
                         Plasmoid.configuration.gpuWarm, Plasmoid.configuration.gpuHot)
    }

    function cpuColor() {
        return tempColor(root.cpuTempText, Plasmoid.configuration.cpuCool,
                         Plasmoid.configuration.cpuWarm, Plasmoid.configuration.cpuHot)
    }

    P5Support.DataSource {
        id: statusSource
        engine: "executable"
        connectedSources: []
        onNewData: function (sourceName, data) {
            root.parse(data["stdout"] || "")
        }
    }

    P5Support.DataSource {
        id: applySource
        engine: "executable"
        connectedSources: []
        onNewData: function (sourceName, data) {
            if (data["exit code"] !== 0)
                console.warn("gpumode: apply failed:", data["stderr"])
        }
    }

    function parse(text) {
        const lines = String(text).split("\n")
        for (let i = 0; i < lines.length; i++) {
            const idx = lines[i].indexOf("=")
            if (idx < 0)
                continue
            const key = lines[i].substring(0, idx).trim()
            const value = lines[i].substring(idx + 1).trim()
            if (key === "mode")
                mode = value
            else if (key === "sclk")
                sclkText = value
            else if (key === "sclkmax")
                sclkMaxText = value
            else if (key === "pwr")
                pwrText = value
            else if (key === "temp")
                gpuTempText = value
            else if (key === "cputemp")
                cpuTempText = value
            else if (key === "available")
                available = value === "1"
            else if (key === "writable")
                writable = value === "1"
            else if (key === "helper")
                helper = value
        }
        if (available && !restored)
            restoreSavedMode()
    }

    // Re-apply the saved mode once after login. Direct sysfs writes do not
    // survive a reboot and there is no system service in the user-only install.
    function restoreSavedMode() {
        if (mode === "unknown" || mode === "" || !canSwitch)
            return
        restored = true
        runSet(mode)
    }

    function refresh() {
        if (root.statusCmd !== "")
            statusSource.disconnectSource(root.statusCmd)
        root.tick++
        root.statusCmd = "sh \"" + root.scripts + "gpumode-status.sh\" #" + root.tick
        statusSource.connectSource(root.statusCmd)
    }

    function runSet(newMode) {
        root.tick++
        if (root.writable) {
            root.applyCmd = "sh \"" + root.scripts + "gpumode-set.sh\" " + newMode + " #" + root.tick
        } else {
            root.applyCmd = "pkexec " + root.helper + " " + newMode + " #" + root.tick
        }
        applySource.connectSource(root.applyCmd)
    }

    function applyMode(newMode) {
        if (applying || !canSwitch)
            return
        applying = true
        runSet(newMode)
        applyCleanup.start()
    }

    Component.onCompleted: root.refresh()

    Timer {
        id: applyCleanup
        interval: 1200
        onTriggered: {
            applySource.disconnectSource(root.applyCmd)
            root.applying = false
            root.refresh()
        }
    }

    Timer {
        interval: 2000
        running: true
        repeat: true
        onTriggered: root.refresh()
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton
        onClicked: modeMenu.popup()
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 8
        spacing: 4

        RowLayout {
            Layout.fillWidth: true
            spacing: 6

            Image {
                source: Qt.resolvedUrl("../images/" + root.modeIcon() + ".svg")
                sourceSize.width: 26
                sourceSize.height: 26
                Layout.preferredWidth: 26
                Layout.preferredHeight: 26
                smooth: true
            }

            PlasmaComponents.Label {
                text: root.available ? (root.canSwitch ? root.mode.toUpperCase()
                                                      : i18n("SIN PERMISO")) : i18n("SIN GPU")
                font.bold: true
                font.pixelSize: Math.round(PlasmaCore.Theme.defaultFont.pixelSize * 1.15)
                color: root.available && root.canSwitch ? PlasmaCore.Theme.textColor
                                                        : PlasmaCore.Theme.negativeTextColor
                Layout.fillWidth: true
                elide: Text.ElideRight
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 6

            Gauge {
                Layout.preferredWidth: 40
                Layout.preferredHeight: 40
                value: Number(root.sclkText) || 0
                maxValue: Number(root.sclkMaxText) || 1450
            }

            ColumnLayout {
                spacing: 0

                PlasmaComponents.Label {
                    text: root.sclkText + " MHz"
                    font.pixelSize: Math.round(PlasmaCore.Theme.defaultFont.pixelSize * 0.95)
                }

                PlasmaComponents.Label {
                    text: root.pwrText + " W"
                    opacity: 0.8
                    font.pixelSize: Math.round(PlasmaCore.Theme.defaultFont.pixelSize * 0.8)
                }
            }

            Item {
                Layout.fillWidth: true
            }
        }

        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: 14

            Donut {
                value: Number(root.gpuTempText) || 0
                ringColor: root.gpuColor()
                centerText: root.gpuTempText + "°"
                caption: i18n("GPU")
            }

            Donut {
                value: Number(root.cpuTempText) || 0
                ringColor: root.cpuColor()
                centerText: root.cpuTempText + "°"
                caption: i18n("CPU")
            }
        }
    }

    PlasmaComponents.Menu {
        id: modeMenu

        PlasmaComponents.MenuItem {
            text: i18n("Rendimiento (152 W)")
            enabled: root.canSwitch
            onTriggered: root.applyMode("perf")
        }
        PlasmaComponents.MenuItem {
            text: i18n("Máximo (197 W)")
            enabled: root.canSwitch
            onTriggered: root.applyMode("max")
        }
        PlasmaComponents.MenuSeparator {}
        PlasmaComponents.MenuItem {
            text: i18n("Eco (90 W)")
            enabled: root.canSwitch
            onTriggered: root.applyMode("eco")
        }
        PlasmaComponents.MenuItem {
            text: i18n("Eco+ (38 W, 300-500 MHz)")
            enabled: root.canSwitch
            onTriggered: root.applyMode("eco2")
        }
        PlasmaComponents.MenuItem {
            text: i18n("Idle (25 W, 300 MHz)")
            enabled: root.canSwitch
            onTriggered: root.applyMode("idle")
        }
        PlasmaComponents.MenuItem {
            text: i18n("Instalar permiso udev (ver README)")
            visible: !root.canSwitch
            enabled: false
        }
    }

}
