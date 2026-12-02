/* WOLF Plasma splash, 1.0.1.
 *
 * One mark on plain white paper. The contours come from wolf-path.json,
 * generated from logo/wolf-os.svg by src/wolf-branding/generate-assets.py.
 * They are fitted to the ink bounding box so the drawn mark is exactly the
 * same size and shape as the logo bitmaps used elsewhere. */
import QtQuick

Rectangle {
    id: root
    color: "#FFFFFF"

    property int stage: 0
    property bool introStarted: false
    property bool markReady: false
    property real drawProgress: 0.0
    readonly property real progress: Math.max(0, Math.min(1, stage / 5))

    // Stroke geometry, loaded from the generated contour file.
    property var contours: []
    property var lengths: []
    property real totalLength: 1.0
    property real inkX: 0
    property real inkY: 0
    property real inkW: 1
    property real inkH: 1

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
        xhr.open("GET", Qt.resolvedUrl("wolf-path.json"))
        xhr.send()
    }

    Canvas {
        id: canvas
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: -36
        width: Math.min(parent.width, parent.height) * 0.36
        height: width
        antialiasing: true
        renderTarget: Canvas.FramebufferObject

        onPaint: {
            var ctx = getContext("2d")
            ctx.clearRect(0, 0, width, height)
            if (!root.markReady || root.contours.length === 0)
                return

            // Fit the ink box into the canvas without distortion.
            var k = Math.min(width / root.inkW, height / root.inkH)
            var ox = (width - root.inkW * k) / 2 - root.inkX * k
            var oy = (height - root.inkH * k) / 2 - root.inkY * k
            var px = function (v) { return v * k }
            var dx = ox
            var dy = oy

            var budget = root.totalLength * Math.max(0.0, Math.min(1.0, root.drawProgress))
            var lineWidth = Math.max(1.6, width * 0.008)

            ctx.strokeStyle = "#000000"
            ctx.fillStyle = "#000000"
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

            // Flood the closed shape with midpoint quadratics so the fill
            // follows the curve of the real mark, not the traced polygon.
            if (root.drawProgress > 0.68) {
                ctx.globalAlpha = Math.min(1.0, (root.drawProgress - 0.68) / 0.24)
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

    Text {
        id: wordmark
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: canvas.bottom
        anchors.topMargin: 10
        text: "WOLF"
        color: "#000000"
        font.pixelSize: 42
        font.weight: Font.Light
        font.letterSpacing: 17
        opacity: Math.max(0, Math.min(1, (root.drawProgress - 0.72) / 0.2))
    }

    Rectangle {
        id: progressTrack
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: wordmark.bottom
        anchors.topMargin: 30
        width: 240
        height: 1
        color: "#000000"
        opacity: 0.14

        Rectangle {
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            height: 1
            width: progressTrack.width * root.progress
            color: "#000000"

            Behavior on width {
                NumberAnimation { duration: 380; easing.type: Easing.OutCubic }
            }
        }
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 40
        text: "DEBIAN 13 · KDE PLASMA 6"
        color: "#000000"
        opacity: 0.3
        font.pixelSize: 9
        font.letterSpacing: 3
    }

    NumberAnimation {
        id: drawAnim
        target: root
        property: "drawProgress"
        from: 0.0
        to: 1.0
        duration: 4200
        easing.type: Easing.Linear
    }

    function startIntro() {
        if (introStarted)
            return
        introStarted = true
        loadMark()
        drawAnim.start()
    }

    onMarkReadyChanged: canvas.requestPaint()
    onDrawProgressChanged: canvas.requestPaint()
    Component.onCompleted: startIntro()
}
