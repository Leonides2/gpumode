// SPDX-FileCopyrightText: 2026 diegodev9 (original author)
// SPDX-FileCopyrightText: 2026 Leonides2
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import org.kde.kirigami as Kirigami

// Small tachometer used next to the GPU clock.
Item {
    id: root

    property real value: 0
    property real maxValue: 1450
    property color needleColor: Kirigami.Theme.textColor
    property color trackColor: Qt.rgba(1, 1, 1, 0.2)

    implicitWidth: 44
    implicitHeight: 44

    onValueChanged: canvas.requestPaint()
    onMaxValueChanged: canvas.requestPaint()
    onNeedleColorChanged: canvas.requestPaint()

    Canvas {
        id: canvas
        anchors.fill: parent

        onPaint: {
            const ctx = getContext("2d")
            ctx.clearRect(0, 0, width, height)
            const cx = width / 2
            const cy = height / 2 + 4
            const r = Math.min(width, height) / 2 - 6
            // 240 degree sweep, starting at 150 degrees (bottom left).
            const from = Math.PI * 5 / 6
            const to = Math.PI * 13 / 6
            const frac = Math.max(0, Math.min(1, root.value / root.maxValue))

            ctx.lineWidth = 3
            ctx.lineCap = "round"

            ctx.strokeStyle = root.trackColor
            ctx.beginPath()
            ctx.arc(cx, cy, r, from, to)
            ctx.stroke()

            // Ticks.
            ctx.strokeStyle = root.trackColor
            ctx.lineWidth = 1.5
            for (let i = 0; i <= 5; i++) {
                const a = from + (to - from) * i / 5
                ctx.beginPath()
                ctx.moveTo(cx + Math.cos(a) * (r - 3), cy + Math.sin(a) * (r - 3))
                ctx.lineTo(cx + Math.cos(a) * (r + 1), cy + Math.sin(a) * (r + 1))
                ctx.stroke()
            }

            const a = from + (to - from) * frac
            ctx.strokeStyle = root.needleColor
            ctx.lineWidth = 2.5
            ctx.beginPath()
            ctx.moveTo(cx, cy)
            ctx.lineTo(cx + Math.cos(a) * (r - 6), cy + Math.sin(a) * (r - 6))
            ctx.stroke()

            ctx.fillStyle = root.needleColor
            ctx.beginPath()
            ctx.arc(cx, cy, 2.5, 0, 2 * Math.PI)
            ctx.fill()
        }
    }
}
