/* WOLF Plasma splash - animated wolf mark on matte black. */
import QtQuick

Rectangle {
    id: root
    color: "#08090A"

    property int stage: 0
    property bool introStarted: false
    property real progress: Math.max(0, Math.min(1, stage / 5))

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
            NumberAnimation { from: 1.04; to: 1.09; duration: 22000; easing.type: Easing.InOutSine }
            NumberAnimation { from: 1.09; to: 1.04; duration: 22000; easing.type: Easing.InOutSine }
        }
    }

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#E608090A" }
            GradientStop { position: 0.55; color: "#6608090A" }
            GradientStop { position: 1.0; color: "#F708090A" }
        }
    }

    Item {
        id: hero
        anchors.centerIn: parent
        anchors.verticalCenterOffset: -46
        width: 360
        height: 360

        Image {
            id: ring
            anchors.centerIn: parent
            width: 320
            height: 320
            source: Qt.resolvedUrl("images/ring.png")
            fillMode: Image.PreserveAspectFit
            asynchronous: true
            opacity: 0

            RotationAnimation on rotation {
                running: true
                loops: Animation.Infinite
                from: 0
                to: 360
                duration: 11000
            }
        }

        Image {
            id: logo
            anchors.centerIn: parent
            width: 196
            height: 147
            source: Qt.resolvedUrl("images/logo.png")
            fillMode: Image.PreserveAspectFit
            asynchronous: true
            opacity: 0
            scale: 0.9

            SequentialAnimation on opacity {
                running: true
                loops: Animation.Infinite
                PauseAnimation { duration: 1600 }
                NumberAnimation { from: 0.86; to: 1.0; duration: 2600; easing.type: Easing.InOutSine }
                NumberAnimation { from: 1.0; to: 0.86; duration: 2600; easing.type: Easing.InOutSine }
            }
        }
    }

    Text {
        id: wordmark
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: hero.bottom
        anchors.topMargin: 8
        text: "WOLF"
        color: "#F4F6F8"
        font.pixelSize: 46
        font.weight: Font.Light
        font.letterSpacing: 16
        opacity: 0
    }

    Text {
        id: tagline
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: wordmark.bottom
        anchors.topMargin: 12
        text: "PRIVATE BY DESIGN  ·  1.0.1"
        color: "#8F9AA6"
        font.pixelSize: 10
        font.letterSpacing: 4
        opacity: 0
    }

    Rectangle {
        id: progressTrack
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: tagline.bottom
        anchors.topMargin: 38
        width: 240
        height: 2
        color: "#22262C"
        opacity: 0

        Rectangle {
            id: progressBar
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            height: 2
            width: progressTrack.width * root.progress
            color: "#F4F6F8"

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
                color: "#B9C2CC"
                opacity: 0.35

                SequentialAnimation on opacity {
                    running: true
                    loops: Animation.Infinite
                    PauseAnimation { duration: index * 320 }
                    NumberAnimation { from: 0.25; to: 1.0; duration: 420 }
                    NumberAnimation { from: 1.0; to: 0.25; duration: 780 }
                    PauseAnimation { duration: 640 }
                }
            }
        }
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 40
        text: "DEBIAN 13  ·  KDE PLASMA 6"
        color: "#5C656F"
        font.pixelSize: 9
        font.letterSpacing: 3
        opacity: 0.8
    }

    ParallelAnimation {
        id: intro
        running: false
        OpacityAnimator { target: logo; from: 0; to: 0.95; duration: 900; easing.type: Easing.OutCubic }
        NumberAnimation { target: logo; property: "scale"; from: 0.9; to: 1.0; duration: 1100; easing.type: Easing.OutCubic }
        OpacityAnimator { target: ring; from: 0; to: 0.85; duration: 1400; easing.type: Easing.OutCubic }
        OpacityAnimator { target: wordmark; from: 0; to: 1; duration: 900; easing.type: Easing.OutCubic }
        OpacityAnimator { target: tagline; from: 0; to: 0.9; duration: 900; easing.type: Easing.OutCubic }
        OpacityAnimator { target: progressTrack; from: 0; to: 1; duration: 900; easing.type: Easing.OutCubic }
        OpacityAnimator { target: dots; from: 0; to: 1; duration: 1200; easing.type: Easing.OutCubic }
    }

    function startIntro() {
        if (!introStarted) {
            introStarted = true
            intro.start()
        }
    }

    onStageChanged: startIntro()
    Component.onCompleted: startIntro()
}