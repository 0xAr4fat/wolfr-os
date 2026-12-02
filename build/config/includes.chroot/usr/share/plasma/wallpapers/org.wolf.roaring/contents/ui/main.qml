/* WOLF animated wallpaper, 1.0.1.
 *
 * Black paint, and the WOLF mark drawn line by line in pure white - the same
 * contours as the logo and the boot screens, taken from images/wolf-path.json
 * (generated from logo/wolf-os-white.svg). Strokes sweep on in 9 s, the mark
 * rests for 5 s, then it redraws. */
import QtQuick
import org.kde.plasma.plasmoid

WallpaperItem {
    id: root

    implicitWidth: 1920
    implicitHeight: 1080

    readonly property real unit: Math.min(root.width, root.height)
    readonly property color paint: "#000000"
    readonly property color ink: "#FFFFFF"

    // 0.0 - 1.0: strokes, then the resting mark.
    property real drawProgress: 0.0
    readonly property real drawDuration: 9000
    readonly property real holdDuration: 5000

    property var contours: []
    property var lengths: []
    property real totalLength: 1.0
    property real inkX: 0
    property real inkY: 0
    property real inkW: 1
    property real inkH: 1
    property bool markReady: false

    function loadMark() {
        var xhr = new XMLHttpRequest()
        xhr.onreadystatechange = function () {
            if (xhr.readyState !== XMLHttpRequest.DONE)
                return
            try {
                var data = JSON.parse(xhr.responseText)
                var polys = data.contours || []
                var lens = []
                var total = 0
                var x0 = 1e9, y0 = 1e9, x1 = -1e9, y1 = -1e9
                for (var i = 0; i < polys.length; ++i) {
                    var poly = polys[i]
                    var len = 0
                    for (var j = 0; j < poly.length; ++j) {
                        var a = poly[j]
                        var b = poly[(j + 1) % poly.length]
                        len += Math.sqrt(Math.pow(b[0] - a[0], 2) + Math.pow(b[1] - a[1], 2))
                        x0 = Math.min(x0, a[0]); x1 = Math.max(x1, a[0])
                        y0 = Math.min(y0, a[1]); y1 = Math.max(y1, a[1])
                    }
                    lens.push(len)
                    total += len
                }
                root.contours = polys
                root.lengths = lens
                root.totalLength = total > 0 ? total : 1
                root.inkX = x0
                root.inkY = y0
                root.inkW = Math.max(1, x1 - x0)
                root.inkH = Math.max(1, y1 - y0)
                root.markReady = true
                canvas.requestPaint()
            } catch (err) {
                root.markReady = false
            }
        }
        xhr.open("GET", Qt.resolvedUrl("images/wolf-path.json"))
        xhr.send()
    }

    Rectangle {
        anchors.fill: parent
        color: root.paint
    }

    // Faint oversized echo of the same mark, for depth.
    Image {
        anchors.right: parent.right
        anchors.rightMargin: -root.unit * 0.24
        anchors.verticalCenter: parent.verticalCenter
        width: root.unit * 1.15
        height: width
        source: Qt.resolvedUrl("images/wolf.png")
        fillMode: Image.PreserveAspectFit
        smooth: true
        opacity: 0.045
        asynchronous: true
    }

    Canvas {
        id: canvas
        anchors.centerIn: parent
        width: root.unit * 0.54
        height: width
        antialiasing: true
        renderTarget: Canvas.FramebufferObject

        onPaint: {
            var ctx = getContext("2d")
            ctx.clearRect(0, 0, width, height)
            if (!root.markReady || root.contours.length === 0)
                return

            var k = Math.min(width / root.inkW, height / root.inkH)
            var ox = (width - root.inkW * k) / 2 - root.inkX * k
            var oy = (height - root.inkH * k) / 2 - root.inkY * k
            var px = function (v) { return v * k }
            var dx = ox
            var dy = oy

            var budget = root.totalLength * Math.max(0.0, Math.min(1.0, root.drawProgress))
            var lineWidth = Math.max(1.6, width * 0.0065)

            ctx.strokeStyle = root.ink
            ctx.fillStyle = root.ink
            ctx.lineWidth = lineWidth
            ctx.lineJoin = "round"
            ctx.lineCap = "round"

            for (var i = 0; i < root.contours.length; ++i) {
                var poly = root.contours[i]
                if (budget <= 0)
                    break
                ctx.beginPath()
                ctx.moveTo(px(poly[0][0]) + dx, px(poly[0][1]) + dy)
                var left = budget
                for (var j = 0; j < poly.length; ++j) {
                    var a = poly[j]
                    var b = poly[(j + 1) % poly.length]
                    var seg = Math.sqrt(Math.pow((b[0] - a[0]) * k, 2) + Math.pow((b[1] - a[1]) * k, 2))
                    if (seg <= 0)
                        continue
                    if (seg <= left) {
                        ctx.lineTo(px(b[0]) + dx, px(b[1]) + dy)
                        left -= seg
                    } else {
                        var t = left / seg
                        ctx.lineTo(px(a[0] + (b[0] - a[0]) * t) + dx,
                                   px(a[1] + (b[1] - a[1]) * t) + dy)
                        left = 0
                        break
                    }
                }
                ctx.stroke()
                budget = left
            }

            if (root.drawProgress > 0.70) {
                ctx.globalAlpha = Math.min(1.0, (root.drawProgress - 0.70) / 0.22)
                ctx.beginPath()
                for (var m = 0; m < root.contours.length; ++m) {
                    var c = root.contours[m]
                    if (c.length < 3)
                        continue
                    ctx.moveTo((px(c[0][0] + c[1][0]) / 2) + dx, (px(c[0][1] + c[1][1]) / 2) + dy)
                    for (var n = 1; n <= c.length; ++n) {
                        var p = c[(n - 1) % c.length]
                        var q = c[n % c.length]
                        ctx.quadraticCurveTo(px(p[0]) + dx, px(p[1]) + dy,
                                             (px(p[0] + q[0]) / 2) + dx, (px(p[1] + q[1]) / 2) + dy)
                    }
                    ctx.closePath()
                }
                ctx.fill("evenodd")
                ctx.globalAlpha = 1.0
            }
        }
    }

    SequentialAnimation on drawProgress {
        running: root.width > 0
        loops: Animation.Infinite
        NumberAnimation { from: 0.0; to: 1.0; duration: root.drawDuration; easing.type: Easing.Linear }
        PauseAnimation { duration: root.holdDuration }
        NumberAnimation { from: 1.0; to: 0.0; duration: 1 }
    }

    onDrawProgressChanged: canvas.requestPaint()
    Component.onCompleted: loadMark()
}
