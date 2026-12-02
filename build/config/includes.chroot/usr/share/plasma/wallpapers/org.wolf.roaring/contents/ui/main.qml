/* WOLF animated wallpaper, version 1.0.1.
 *
 * Black paint, and the WOLF mark drawn line by line in pure white - the
 * same contours as the logo and the boot screens, taken from
 * images/wolf-path.json (generated from logo/wolf-os-white.svg). The
 * drawing loops: strokes sweep on in 9 s, the mark rests for 5 s, repeats. */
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
    property bool markReady: false

    function loadMark() {
        var xhr = new XMLHttpRequest()
        xhr.onreadystatechange = function () {
            if (xhr.readyState !== XMLHttpRequest.DONE)
                return
            try {
                var data = JSON.parse(xhr.responseText)
                root.contours = data.contours || []
                var lens = []
                var total = 0
                for (var i = 0; i < root.contours.length; ++i) {
                    var poly = root.contours[i]
                    var len = 0
                    for (var j = 0; j < poly.length; ++j) {
                        var a = poly[j]
                        var b = poly[(j + 1) % poly.length]
                        len += Math.sqrt(Math.pow(b[0] - a[0], 2) + Math.pow(b[1] - a[1], 2))
                    }
                    lens.push(len)
                    total += len
                }
                root.lengths = lens
                root.totalLength = total > 0 ? total : 1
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
        anchors.rightMargin: -root.unit * 0.30
        anchors.verticalCenter: parent.verticalCenter
        width: root.unit * 1.45
        height: width * 0.75
        source: Qt.resolvedUrl("images/wolf.png")
        fillMode: Image.PreserveAspectFit
        smooth: true
        opacity: 0.05
        asynchronous: true
    }

    Canvas {
        id: canvas
        anchors.centerIn: parent
        width: root.unit * 0.62
        height: width * 0.75
        antialiasing: true
        renderTarget: Canvas.FramebufferObject

        onPaint: {
            var ctx = getContext("2d")
            ctx.clearRect(0, 0, width, height)
            if (!root.markReady || root.contours.length === 0)
                return

            var sx = width / 1024
            var sy = height / 768
            var budget = root.totalLength * Math.max(0.0, Math.min(1.0, root.drawProgress))
            var lineWidth = Math.max(2, width * 0.0075)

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
                ctx.moveTo(poly[0][0] * sx, poly[0][1] * sy)
                var left = budget
                for (var j = 0; j < poly.length; ++j) {
                    var a = poly[j]
                    var b = poly[(j + 1) % poly.length]
                    var dx = (b[0] - a[0]) * sx
                    var dy = (b[1] - a[1]) * sy
                    var seg = Math.sqrt(dx * dx + dy * dy)
                    if (seg <= 0)
                        continue
                    if (seg <= left) {
                        ctx.lineTo(b[0] * sx, b[1] * sy)
                        left -= seg
                    } else {
                        var t = left / seg
                        ctx.lineTo((a[0] + (b[0] - a[0]) * t) * sx,
                                   (a[1] + (b[1] - a[1]) * t) * sy)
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
                for (var k = 0; k < root.contours.length; ++k) {
                    var c = root.contours[k]
                    ctx.moveTo(c[0][0] * sx, c[0][1] * sy)
                    for (var m = 1; m < c.length; ++m)
                        ctx.lineTo(c[m][0] * sx, c[m][1] * sy)
                    ctx.closePath()
                }
                ctx.fill("evenodd")
                ctx.globalAlpha = 1.0
            }
        }
    }

    // Pen: a soft dot riding the drawing edge.
    Rectangle {
        id: pen
        width: root.unit * 0.010
        height: width
        radius: width / 2
        color: root.ink
        opacity: root.drawProgress > 0.01 && root.drawProgress < 0.90 ? 0.9 : 0.0
        x: canvas.x + canvas.width * 0.34 + Math.sin(root.drawProgress * Math.PI * 3.1) * canvas.width * 0.22
        y: canvas.y + canvas.height * 0.80 - root.drawProgress * canvas.height * 0.66

        SequentialAnimation on opacity {
            running: true
            loops: Animation.Infinite
            NumberAnimation { from: 0.55; to: 0.95; duration: 700; easing.type: Easing.InOutSine }
            NumberAnimation { from: 0.95; to: 0.55; duration: 700; easing.type: Easing.InOutSine }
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
