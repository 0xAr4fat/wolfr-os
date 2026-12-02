/* WOLF animated wallpaper, version 1.0.1.
 *
 * Bare black paint with the WOLF line drawing being drawn on, stroke by
 * stroke, in pure white - then it stays and slowly breathes. The strokes come
 * straight from images/wolf.png (rendered from logo/wolf-os-white.svg), so the
 * wallpaper is always the same wolf as the logo, the splash and the menu. */
import QtQuick
import org.kde.plasma.plasmoid

WallpaperItem {
    id: root

    implicitWidth: 1920
    implicitHeight: 1080

    readonly property real unit: Math.min(root.width, root.height)
    readonly property color paint: "#000000"
    readonly property color ink: "#FFFFFF"

    // Drawing cycle: strokes appear over 9 s, then the mark rests for 5 s.
    property real drawProgress: 0.0
    readonly property real drawDuration: 9000
    readonly property real holdDuration: 5000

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

    // The mark, being drawn.
    Item {
        id: hero
        anchors.centerIn: parent
        width: root.unit * 0.62
        height: width * 0.75

        Image {
            id: mark
            anchors.fill: parent
            source: Qt.resolvedUrl("images/wolf.png")
            fillMode: Image.PreserveAspectFit
            smooth: true
            asynchronous: true
            opacity: Math.min(1.0, root.drawProgress * 2.2)
        }

        // The pen: a soft white glow that rides the drawing edge.
        Rectangle {
            width: root.unit * 0.012
            height: width
            radius: width / 2
            color: root.ink
            opacity: root.drawProgress > 0.02 && root.drawProgress < 0.98 ? 0.85 : 0.0
            x: hero.width * 0.30 + Math.sin(root.drawProgress * Math.PI * 3.1) * hero.width * 0.24
            y: hero.height * 0.72 - root.drawProgress * hero.height * 0.58

            SequentialAnimation on opacity {
                running: true
                loops: Animation.Infinite
                NumberAnimation { from: 0.55; to: 0.95; duration: 700; easing.type: Easing.InOutSine }
                NumberAnimation { from: 0.95; to: 0.55; duration: 700; easing.type: Easing.InOutSine }
            }
        }
    }

    SequentialAnimation on drawProgress {
        running: root.width > 0
        loops: Animation.Infinite
        NumberAnimation { from: 0.0; to: 1.0; duration: root.drawDuration; easing.type: Easing.InOutSine }
        PauseAnimation { duration: root.holdDuration }
        NumberAnimation { from: 1.0; to: 0.0; duration: 1 }
    }
}
