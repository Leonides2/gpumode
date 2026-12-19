// SPDX-FileCopyrightText: 2026 diegodev9 (original author)
// SPDX-FileCopyrightText: 2026 Leonides2
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.plasma5support as P5Support
import org.kde.plasma.plasmoid
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: root

    // In a panel show an icon (plus temperature) that opens a popup;
    // on the desktop show the full widget directly.
    readonly property bool inPanel: Plasmoid.formFactor === PlasmaCore.Types.Horizontal
                                    || Plasmoid.formFactor === PlasmaCore.Types.Vertical
    preferredRepresentation: inPanel ? compactRepresentation : fullRepresentation

    Plasmoid.backgroundHints: PlasmaCore.Types.DefaultBackground | PlasmaCore.Types.ConfigurableBackground
    Plasmoid.icon: Qt.resolvedUrl("../images/" + root.modeIcon(root.mode) + ".svg")

    toolTipMainText: i18n("GPU Mode")
    toolTipSubText: !root.available ? i18n("No AMD GPU found")
                    : root.kindLabel() + " · " + root.modeTitle(root.mode) + " · " + root.sclkText + " MHz"
                      + (root.pwrText !== "-" ? " · " + root.pwrText + " W" : "")
                      + " · GPU " + root.gpuTempText + "° · CPU " + root.cpuTempText + "°"

    // Status, filled by gpumode-status.sh.
    property bool available: true
    property string kind: ""            // "dedicated" | "integrated"
    property var modes: []
    property var caps: ({})             // dedicated only: mode -> watts
    property string mode: "?"
    property string saved: ""
    property string sclkText: "--"
    property string sclkMaxText: "1450"
    property string mclkText: "-"
    property string pwrText: "-"
    property string gpuTempText: "--"
    property string cpuTempText: "--"
    property bool writable: false
    property string helper: ""

    property bool applying: false
    property string lastError: ""
    property bool restored: false

    readonly property bool canSwitch: root.writable || (root.kind === "dedicated" && root.helper !== "")
    readonly property string scripts: String(Qt.resolvedUrl("../scripts/")).replace(/^file:\/\//, "")

    // The executable engine runs a command only when its source is created,
    // so consecutive runs use different source names (a trailing shell comment).
    // The names must be reused: DataSource.data keeps every key forever, and
    // an ever-growing map ends up pinning plasmashell's main thread.
    property int tick: 0

    function shq(s) {
        return "'" + String(s).replace(/'/g, "'\\''") + "'"
    }

    function modeIcon(m) {
        switch (m) {
        case "idle":
        case "low":
            return "tree-full"
        case "eco2":
            return "tree-sparse"
        case "eco":
        case "auto":
            return "tree-bare"
        case "perf":
        case "high":
            return "flame-small"
        case "max":
            return "flame-big"
        default:
            return "tree-full"
        }
    }

    function modeTitle(m) {
        switch (m) {
        case "idle": return i18n("Idle")
        case "eco2": return i18n("Eco+")
        case "eco": return i18n("Eco")
        case "perf": return i18n("Performance")
        case "max": return i18n("Maximum")
        case "low": return i18n("Low")
        case "auto": return i18n("Auto")
        case "high": return i18n("High")
        case "custom": return i18n("Custom")
        default: return "?"
        }
    }

    function modeDescription(m) {
        if (root.kind === "dedicated") {
            const w = root.caps[m]
            return w !== undefined ? i18n("Power cap %1 W", w) : ""
        }
        switch (m) {
        case "low": return i18n("Lowest clocks, least power and heat")
        case "auto": return i18n("Driver decides (default)")
        case "high": return i18n("Highest clocks all the time")
        default: return ""
        }
    }

    function kindLabel() {
        return root.kind === "integrated" ? i18n("Integrated GPU") : i18n("Dedicated GPU")
    }

    function tempColor(text, cool, warm, hot) {
        const t = Number(text)
        if (text === "-" || text === "--" || isNaN(t))
            return Kirigami.Theme.disabledTextColor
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

    function statusMessage() {
        if (root.lastError !== "")
            return root.lastError
        if (!root.available)
            return i18n("No AMD GPU found")
        if (!root.canSwitch)
            return root.kind === "integrated"
                ? i18n("No write access to the DPM level. Run system/install-udev.sh with sudo.")
                : i18n("No write access to the power cap. Run system/install-udev.sh with sudo.")
        return ""
    }

    P5Support.DataSource {
        id: statusSource
        engine: "executable"
        connectedSources: []
        onNewData: function (sourceName, data) {
            disconnectSource(sourceName)
            root.parse(data["stdout"] || "")
        }
    }

    P5Support.DataSource {
        id: applySource
        engine: "executable"
        connectedSources: []
        // Fires when the command exits, however long pkexec waits.
        onNewData: function (sourceName, data) {
            disconnectSource(sourceName)
            if (data["exit code"] !== 0) {
                const err = String(data["stderr"] || "").trim()
                root.lastError = err !== "" ? err : i18n("Could not change mode (exit code %1)", data["exit code"])
                console.warn("gpumode: apply failed:", root.lastError)
            } else {
                root.lastError = ""
            }
            root.applying = false
            applyWatchdog.stop()
            root.refresh()
        }
    }

    function parse(text) {
        const lines = String(text).split("\n")
        const newCaps = {}
        let newModes = null
        for (let i = 0; i < lines.length; i++) {
            const idx = lines[i].indexOf("=")
            if (idx < 0)
                continue
            const key = lines[i].substring(0, idx).trim()
            const value = lines[i].substring(idx + 1).trim()
            if (key.startsWith("cap_"))
                newCaps[key.substring(4)] = value
            else if (key === "modes")
                newModes = value === "" ? [] : value.split(" ")
            else if (key === "kind")
                kind = value
            else if (key === "mode")
                mode = value
            else if (key === "saved")
                saved = value
            else if (key === "sclk")
                sclkText = value
            else if (key === "sclkmax")
                sclkMaxText = value
            else if (key === "mclk")
                mclkText = value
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
        caps = newCaps
        if (newModes !== null && newModes.join(" ") !== modes.join(" "))
            modes = newModes
        if (!restored) {
            restored = true
            restoreSavedMode()
        }
    }

    // Re-apply the saved mode once after login: sysfs settings do not survive
    // a reboot. Only with direct write access, so login never asks for a
    // password through pkexec.
    function restoreSavedMode() {
        if (!available || !writable || saved === "" || saved === mode)
            return
        runSet(saved)
    }

    function refresh() {
        root.tick = (root.tick + 1) % 16
        statusSource.connectSource("sh " + shq(root.scripts + "gpumode-status.sh") + " #" + root.tick)
    }

    function runSet(newMode) {
        root.tick = (root.tick + 1) % 16
        root.applying = true
        applyWatchdog.restart()
        applySource.connectSource("sh " + shq(root.scripts + "gpumode-set.sh") + " " + shq(newMode) + " #" + root.tick)
    }

    function applyMode(newMode) {
        if (applying || !canSwitch || newMode === mode)
            return
        runSet(newMode)
    }

    Component.onCompleted: root.refresh()

    // Unblocks the UI if a command never reports back.
    Timer {
        id: applyWatchdog
        interval: 120000
        onTriggered: root.applying = false
    }

    Timer {
        interval: 2000
        running: true
        repeat: true
        onTriggered: root.refresh()
    }

    compactRepresentation: MouseArea {
        id: compact

        readonly property bool vertical: Plasmoid.formFactor === PlasmaCore.Types.Vertical
        readonly property real iconSize: vertical ? width : height
        readonly property bool showText: !vertical && Plasmoid.configuration.compactShowTemp && root.available

        Layout.minimumWidth: vertical ? -1 : iconSize + (showText ? tempLabel.implicitWidth + Kirigami.Units.smallSpacing : 0)
        Layout.minimumHeight: vertical ? width : -1

        acceptedButtons: Qt.LeftButton
        hoverEnabled: true
        onClicked: root.expanded = !root.expanded

        Image {
            id: compactIcon
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            width: compact.iconSize
            height: compact.iconSize
            sourceSize.width: width
            sourceSize.height: height
            fillMode: Image.PreserveAspectFit
            smooth: true
            source: Qt.resolvedUrl("../images/" + root.modeIcon(root.mode) + ".svg")
        }

        PlasmaComponents.Label {
            id: tempLabel
            visible: compact.showText
            anchors.left: compactIcon.right
            anchors.leftMargin: Kirigami.Units.smallSpacing
            anchors.verticalCenter: parent.verticalCenter
            text: root.gpuTempText + "°"
            color: root.gpuColor()
            font.bold: true
        }
    }

    fullRepresentation: Item {
        id: full

        readonly property real margin: root.inPanel ? 0 : Kirigami.Units.smallSpacing * 2

        Layout.minimumWidth: Kirigami.Units.gridUnit * 11
        Layout.preferredWidth: Kirigami.Units.gridUnit * 13
        Layout.minimumHeight: content.implicitHeight + margin * 2
        Layout.preferredHeight: content.implicitHeight + margin * 2

        ColumnLayout {
            id: content
            anchors.fill: parent
            anchors.margins: full.margin
            spacing: Kirigami.Units.smallSpacing

            RowLayout {
                Layout.fillWidth: true
                spacing: Kirigami.Units.smallSpacing * 2

                Image {
                    source: Qt.resolvedUrl("../images/" + root.modeIcon(root.mode) + ".svg")
                    sourceSize.width: Kirigami.Units.iconSizes.medium
                    sourceSize.height: Kirigami.Units.iconSizes.medium
                    Layout.preferredWidth: Kirigami.Units.iconSizes.medium
                    Layout.preferredHeight: Kirigami.Units.iconSizes.medium
                    smooth: true
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 0

                    PlasmaComponents.Label {
                        Layout.fillWidth: true
                        text: root.available ? root.modeTitle(root.mode).toUpperCase() : i18n("NO GPU")
                        font.bold: true
                        font.pixelSize: Math.round(Kirigami.Theme.defaultFont.pixelSize * 1.15)
                        color: root.available ? Kirigami.Theme.textColor : Kirigami.Theme.negativeTextColor
                        elide: Text.ElideRight
                    }

                    PlasmaComponents.Label {
                        Layout.fillWidth: true
                        visible: root.available
                        text: root.kindLabel()
                        opacity: 0.7
                        font.pixelSize: Math.round(Kirigami.Theme.defaultFont.pixelSize * 0.8)
                        elide: Text.ElideRight
                    }
                }

                PlasmaComponents.BusyIndicator {
                    visible: root.applying
                    running: root.applying
                    Layout.preferredWidth: Kirigami.Units.iconSizes.smallMedium
                    Layout.preferredHeight: Kirigami.Units.iconSizes.smallMedium
                }
            }

            RowLayout {
                Layout.fillWidth: true
                visible: root.available
                spacing: Kirigami.Units.smallSpacing * 2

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
                        font.pixelSize: Math.round(Kirigami.Theme.defaultFont.pixelSize * 0.95)
                    }

                    // APUs report no power; show the memory clock instead.
                    PlasmaComponents.Label {
                        text: root.pwrText !== "-" ? root.pwrText + " W"
                                                   : i18n("Memory %1 MHz", root.mclkText)
                        opacity: 0.8
                        font.pixelSize: Math.round(Kirigami.Theme.defaultFont.pixelSize * 0.8)
                    }
                }

                Item {
                    Layout.fillWidth: true
                }
            }

            RowLayout {
                Layout.alignment: Qt.AlignHCenter
                spacing: Kirigami.Units.gridUnit

                Donut {
                    visible: root.available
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

            Flow {
                Layout.fillWidth: true
                visible: root.available
                spacing: Kirigami.Units.smallSpacing

                Repeater {
                    model: root.modes

                    PlasmaComponents.ToolButton {
                        required property string modelData

                        text: root.modeTitle(modelData)
                        icon.source: Qt.resolvedUrl("../images/" + root.modeIcon(modelData) + ".svg")
                        checkable: false
                        checked: root.mode === modelData
                        enabled: root.canSwitch && !root.applying
                        onClicked: root.applyMode(modelData)

                        QQC2.ToolTip.text: root.modeDescription(modelData)
                        QQC2.ToolTip.visible: hovered && QQC2.ToolTip.text !== ""
                        QQC2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    }
                }
            }

            PlasmaComponents.Label {
                Layout.fillWidth: true
                visible: text !== ""
                text: root.statusMessage()
                wrapMode: Text.WordWrap
                color: Kirigami.Theme.negativeTextColor
                font.pixelSize: Math.round(Kirigami.Theme.defaultFont.pixelSize * 0.8)
            }
        }
    }
}
