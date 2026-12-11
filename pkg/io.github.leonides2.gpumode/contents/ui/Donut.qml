// SPDX-FileCopyrightText: 2026 diegodev9 (original author)
// SPDX-FileCopyrightText: 2026 Leonides2
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents

// Donut gauge used for the temperature readouts.
Item {
    id: root

    property real value: 0
    property real maxValue: 100
    property color ringColor: "#da4453"
    property color trackColor: Qt.rgba(1, 1, 1, 0.15)
    property string centerText: ""
    property string caption: ""

    implicitWidth: 64
    implicitHeight: 64

    onValueChanged: canvas.requestPaint()
    onRingColorChanged: canvas.requestPaint()
    onTrackColorChanged: canvas.requestPaint()

    Canvas {
        id: canvas
        anchors.fill: parent

        onPaint: {
            const ctx = getContext("2d")
            ctx.clearRect(0, 0, width, height)
            const cx = width / 2
            const cy = height / 2
            const r = Math.min(width, height) / 2 - 5
            const start = -Math.PI / 2
            const frac = Math.max(0, Math.min(1, root.value / root.maxValue))

            ctx.lineWidth = 6
            ctx.lineCap = "round"

            ctx.strokeStyle = root.trackColor
            ctx.beginPath()
            ctx.arc(cx, cy, r, 0, 2 * Math.PI)
            ctx.stroke()

            if (frac > 0.005) {
                ctx.strokeStyle = root.ringColor
                ctx.beginPath()
                ctx.arc(cx, cy, r, start, start + frac * 2 * Math.PI)
                ctx.stroke()
            }
        }
    }

    Column {
        anchors.centerIn: parent
        spacing: -2

        PlasmaComponents.Label {
            text: root.centerText
            font.bold: true
            font.pixelSize: Math.round(Kirigami.Theme.defaultFont.pixelSize * 0.95)
            anchors.horizontalCenter: parent.horizontalCenter
        }

        PlasmaComponents.Label {
            text: root.caption
            opacity: 0.75
            font.pixelSize: Math.round(Kirigami.Theme.defaultFont.pixelSize * 0.7)
            anchors.horizontalCenter: parent.horizontalCenter
        }
    }
}
