/* WOLF Plasma splash - the black WOLF mark is drawn stroke by stroke on
 * white paper, then painted solid black. Same mark as the logo, the menu,
 * the wallpaper and the boot screens. */
import QtQuick

Rectangle {
    id: root
    color: "#FFFFFF"

    property int stage: 0
    property bool introStarted: false
    property real drawProgress: 0.0
    readonly property real progress: Math.max(0, Math.min(1, stage / 5))

    Image {
        id: background
        anchors.fill: parent
        source: Qt.resolvedUrl("images/background.jpg")
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        opacity: 0.6
        scale: 1.04

        SequentialAnimation on scale {
            running: true
            loops: Animation.Infinite
            NumberAnimation { from: 1.04; to: 1.08; duration: 22000; easing.type: Easing.InOutSine }
            NumberAnimation { from: 1.08; to: 1.04; duration: 22000; easing.type: Easing.InOutSine }
        }
    }

    // The full drawing fades in behind the strokes.
    Image {
        id: drawnMark
        anchors.centerIn: parent
        anchors.verticalCenterOffset: -52
        width: Math.min(parent.width, parent.height) * 0.36
        height: width * 0.75
        source: Qt.resolvedUrl("images/logo.png")
        fillMode: Image.PreserveAspectFit
        asynchronous: true
        opacity: drawProgress > 0.55 ? Math.min(1.0, (drawProgress - 0.55) * 1.6) : 0.0
    }

    // The pen that draws it, then fades away.
    Rectangle {
        id: pen
        width: 5
        height: 5
        radius: 2.5
        color: "#000000"
        opacity: root.stage > 0 && drawProgress < 0.99 ? 0.9 : 0.0
        x: drawnMark.x + drawnMark.width * 0.30 + Math.sin(drawProgress * Math.PI * 3.1) * drawnMark.width * 0.24
        y: drawnMark.y + drawnMark.height * 0.74 - drawProgress * drawnMark.height * 0.62

        SequentialAnimation on opacity {
            running: true
            loops: Animation.Infinite
            NumberAnimation { from: 0.5; to: 1.0; duration: 620; easing.type: Easing.InOutSine }
            NumberAnimation { from: 1.0; to: 0.5; duration: 620; easing.type: Easing.InOutSine }
        }
    }

    Text {
        id: wordmark
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: drawnMark.bottom
        anchors.topMargin: 10
        text: "WOLF"
        color: "#000000"
        font.pixelSize: 44
        font.weight: Font.Light
        font.letterSpacing: 16
        opacity: 0
    }

    Text {
        id: tagline
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: wordmark.bottom
        anchors.topMargin: 12
        text: "PRIVATE BY DESIGN · 1.0.1"
        color: "#000000"
        opacity: 0.55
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

    Row {
        id: dots
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: progressTrack.bottom
        anchors.topMargin: 18
        spacing: 9
        opacity: 0

        Repeater {
            model: 3

            Rectangle {
                width: 5
                height: 5
                radius: 2.5
                color: "#000000"

                SequentialAnimation on opacity {
                    running: true
                    loops: Animation.Infinite
                    PauseAnimation { duration: index * 320 }
                    NumberAnimation { from: 0.2; to: 0.9; duration: 420 }
                    NumberAnimation { from: 0.9; to: 0.2; duration: 780 }
                    PauseAnimation { duration: 640 }
                }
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

    // Strokes sweep on over 3.4 s, then the mark is painted solid.
    NumberAnimation {
        id: drawAnim
        target: root
        property: "drawProgress"
        from: 0.0
        to: 1.0
        duration: 3400
        easing.type: Easing.InOutSine
    }

    ParallelAnimation {
        id: intro
        running: false
        OpacityAnimator { target: wordmark; from: 0; to: 1; duration: 900; easing.type: Easing.OutCubic }
        OpacityAnimator { target: tagline; from: 0; to: 0.55; duration: 900; easing.type: Easing.OutCubic }
        OpacityAnimator { target: progressTrack; from: 0; to: 1; duration: 900; easing.type: Easing.OutCubic }
        OpacityAnimator { target: dots; from: 0; to: 1; duration: 1200; easing.type: Easing.OutCubic }
    }

    function startIntro() {
        if (!introStarted) {
            introStarted = true
            drawAnim.start()
            intro.start()
        }
    }

    onStageChanged: startIntro()
    Component.onCompleted: startIntro()
}
