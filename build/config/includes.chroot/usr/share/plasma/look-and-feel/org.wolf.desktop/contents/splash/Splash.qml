/* WOLF Plasma splash.
 *
 * The black WOLF mark is drawn line by line on white paper exactly as the
 * real vector is authored: the contours come from wolf-path.json, produced
 * by src/wolf-branding/generate-assets.py from logo/wolf-os.svg. When the
 * last stroke lands, the shape is flooded with black paint and the wordmark
 * fades in. */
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
        xhr.open("GET", Qt.resolvedUrl("wolf-path.json"))
        xhr.send()
    }

    Image {
        id: background
        anchors.fill: parent
        source: Qt.resolvedUrl("images/background.jpg")
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        opacity: 0.55
        scale: 1.04

        SequentialAnimation on scale {
            running: true
            loops: Animation.Infinite
            NumberAnimation { from: 1.04; to: 1.08; duration: 22000; easing.type: Easing.InOutSine }
            NumberAnimation { from: 1.08; to: 1.04; duration: 22000; easing.type: Easing.InOutSine }
        }
    }

    /* Clockwise sweep: the outline is stroked up to drawProgress, then the
       closed shape is filled. Corners stay crisp because the polygons are
       the real contour, not a bitmap trace at display resolution. */
    Canvas {
        id: canvas
        anchors.centerIn: parent
        anchors.verticalCenterOffset: -52
        width: Math.min(parent.width, parent.height) * 0.44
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
            var lineWidth = Math.max(2, width * 0.011)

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

            // Paint: flood the closed shape once the outline is complete.
            if (root.drawProgress > 0.68) {
                ctx.globalAlpha = Math.min(1.0, (root.drawProgress - 0.68) / 0.24)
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

    Text {
        id: wordmark
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: canvas.bottom
        anchors.topMargin: 14
        text: "WOLF"
        color: "#000000"
        font.pixelSize: 44
        font.weight: Font.Light
        font.letterSpacing: 16
        opacity: Math.max(0, Math.min(1, (root.drawProgress - 0.72) / 0.2))
    }

    Text {
        id: tagline
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: wordmark.bottom
        anchors.topMargin: 12
        text: "PRIVATE BY DESIGN · 1.0.1"
        color: "#000000"
        opacity: 0.55 * Math.max(0, Math.min(1, (root.drawProgress - 0.78) / 0.2))
        font.pixelSize: 10
        font.letterSpacing: 4
    }

    Rectangle {
        id: progressTrack
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: tagline.bottom
        anchors.topMargin: 36
        width: 240
        height: 1
        color: "#000000"
        opacity: 0.15

        Rectangle {
            id: progressBar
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
        opacity: 0.35
        font.pixelSize: 9
        font.letterSpacing: 3
    }

    // 4.2 s of drawing, then the paint floods in and the words appear.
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
    onStageChanged: startIntro()
    Component.onCompleted: startIntro()
}
