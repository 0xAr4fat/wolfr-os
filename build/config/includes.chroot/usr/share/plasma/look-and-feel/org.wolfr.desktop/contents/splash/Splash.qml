/* WOLFR OS Plasma splash — dark navy, steel-blue progress, wolf mark. */
import QtQuick

Rectangle {
    id: root
    color: "#03070D"

    property int stage: 0
    property bool introStarted: false
    property real progress: Math.max(0, Math.min(1, stage / 5))

    Image {
        id: background
        anchors.fill: parent
        source: "images/background.jpg"
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        opacity: 0.86
    }

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#CC03070D" }
            GradientStop { position: 0.55; color: "#7703070D" }
            GradientStop { position: 1.0; color: "#F203070D" }
        }
    }

    Image {
        id: logo
        anchors.centerIn: parent
        anchors.verticalCenterOffset: -56
        source: "images/logo.png"
        sourceSize.width: 320
        sourceSize.height: 240
        fillMode: Image.PreserveAspectFit
        asynchronous: true
        opacity: 0
        scale: 0.94
    }

    Text {
        id: wordmark
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: logo.bottom
        anchors.topMargin: 26
        text: "WOLFR OS"
        color: "#F4F8FC"
        font.pixelSize: 28
        font.weight: Font.Light
        font.letterSpacing: 7
        opacity: 0
    }

    Text {
        id: tagline
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: wordmark.bottom
        anchors.topMargin: 10
        text: "PRIVATE BY DESIGN"
        color: "#7FA8C6"
        font.pixelSize: 11
        font.letterSpacing: 4
        opacity: 0
    }

    Rectangle {
        id: progressTrack
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: tagline.bottom
        anchors.topMargin: 34
        width: 260
        height: 2
        color: "#22384A"
        opacity: 0

        Rectangle {
            id: progressBar
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            height: 2
            width: progressTrack.width * root.progress
            color: "#2F6690"

            Behavior on width {
                NumberAnimation { duration: 420; easing.type: Easing.OutCubic }
            }
        }
    }

    Text {
        id: footer
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 38
        text: "DEBIAN 13  ·  KDE PLASMA 6"
        color: "#5E7E96"
        font.pixelSize: 10
        font.letterSpacing: 3
        opacity: 0
    }

    ParallelAnimation {
        id: intro
        running: false
        OpacityAnimator { target: logo; from: 0; to: 1; duration: 900; easing.type: Easing.OutCubic }
        NumberAnimation { target: logo; property: "scale"; from: 0.94; to: 1.0; duration: 1200; easing.type: Easing.OutCubic }
        OpacityAnimator { target: wordmark; from: 0; to: 1; duration: 900; easing.type: Easing.OutCubic }
        OpacityAnimator { target: tagline; from: 0; to: 1; duration: 900; easing.type: Easing.OutCubic }
        OpacityAnimator { target: progressTrack; from: 0; to: 1; duration: 900; easing.type: Easing.OutCubic }
        OpacityAnimator { target: footer; from: 0; to: 0.85; duration: 1200; easing.type: Easing.OutCubic }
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
