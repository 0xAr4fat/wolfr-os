/* WOLF Plasma splash, 1.0.1.
 *
 * One mark on plain white paper, like the boot screens: the mark and the
 * wordmark are bitmaps generated from logo/wolf-os.svg, so the whole boot
 * sequence keeps exactly one shape.
 *
 * The mark fades in and settles, the wordmark and version follow, and the
 * hairline at the bottom reports Plasma's start-up stages.
 *
 * No Canvas (its paint callback is what leaves a splash blank when it fails)
 * and no logging: the splash object has no print function. */
import QtQuick

Rectangle {
    id: root
    color: "#FFFFFF"

    property int stage: 0
    property bool markReady: false
    readonly property real progress: Math.max(0, Math.min(1, stage / 6))
    readonly property real unit: Math.min(width, height)

    Image {
        id: mark
        width: Math.round(root.unit * 0.30)
        height: Math.round(width * (229.0 / 222.0))
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: -Math.round(root.unit * 0.045)
        source: Qt.resolvedUrl("images/mark.png")
        fillMode: Image.PreserveAspectFit
        smooth: true
        asynchronous: true
        transformOrigin: Item.Center
        opacity: 0.0
        scale: 0.96

        SequentialAnimation {
            id: settle
            NumberAnimation { target: mark; property: "opacity"; from: 0.0; to: 1.0; duration: 700; easing.type: Easing.OutCubic }
            NumberAnimation { target: mark; property: "scale"; from: 0.96; to: 1.0; duration: 900; easing.type: Easing.OutCubic }
            SequentialAnimation {
                loops: Animation.Infinite
                NumberAnimation { target: mark; property: "opacity"; from: 1.0; to: 0.9; duration: 2200; easing.type: Easing.InOutSine }
                NumberAnimation { target: mark; property: "opacity"; from: 0.9; to: 1.0; duration: 2200; easing.type: Easing.InOutSine }
            }
        }

        function startSettle() {
            if (root.markReady)
                return
            root.markReady = true
            settle.start()
        }

        onStatusChanged: {
            if (status === Image.Ready)
                startSettle()
        }

        Component.onCompleted: {
            if (status === Image.Ready)
                startSettle()
        }
    }

    Image {
        id: word
        width: Math.round(root.unit * 0.20)
        height: Math.round(width * (110.0 / 420.0))
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: mark.bottom
        anchors.topMargin: Math.round(root.unit * 0.020)
        source: Qt.resolvedUrl("images/wordmark.png")
        fillMode: Image.PreserveAspectFit
        smooth: true
        asynchronous: true
        opacity: 0.0

        SequentialAnimation on opacity {
            running: root.markReady
            PauseAnimation { duration: 900 }
            NumberAnimation { from: 0.0; to: 1.0; duration: 700; easing.type: Easing.OutCubic }
        }
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: word.bottom
        anchors.topMargin: Math.round(root.unit * 0.010)
        text: "WOLF 1.0.1"
        color: "#111111"
        font.pixelSize: Math.max(10, Math.round(root.unit * 0.0135))
        font.letterSpacing: Math.max(1, Math.round(root.unit * 0.005))
        opacity: 0.0

        SequentialAnimation on opacity {
            running: root.markReady
            PauseAnimation { duration: 1300 }
            NumberAnimation { from: 0.0; to: 0.62; duration: 700; easing.type: Easing.OutCubic }
        }
    }

    Rectangle {
        id: progressTrack
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.verticalCenter
        anchors.topMargin: Math.round(root.unit * 0.235)
        width: Math.round(root.unit * 0.18)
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
        anchors.bottomMargin: Math.round(root.unit * 0.045)
        text: "DEBIAN 13 \u00b7 KDE PLASMA 6"
        color: "#000000"
        opacity: 0.32
        font.pixelSize: Math.max(8, Math.round(root.unit * 0.0095))
        font.letterSpacing: Math.max(2, Math.round(root.unit * 0.0035))
    }
}
