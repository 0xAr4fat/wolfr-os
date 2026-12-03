/* WOLF animated wallpaper, 1.0.1.
 *
 * Matte black paint, and the WOLF mark - cut from logo/wolf-os-white.svg, the
 * same geometry as the boot screens - rises out of the dark, the wordmark
 * follows, and a soft band of light drifts across the screen the whole time.
 * The cycle is 16 s and then repeats.
 *
 * Everything is a pre-rendered image: no Canvas and no XMLHttpRequest, so the
 * wallpaper cannot end up blank or frozen on a live boot. */
import QtQuick
import org.kde.plasma.plasmoid

WallpaperItem {
    id: root

    implicitWidth: 1920
    implicitHeight: 1080

    readonly property real unit: Math.min(root.width, root.height)
    readonly property color paint: "#000000"

    // 0..1: the mark and the wordmark rise together, rest, then fall away.
    property real reveal: 0.0
    property real wordReveal: 0.0
    property real breath: 1.0
    property real sheenX: -1.15

    Rectangle {
        anchors.fill: parent
        color: root.paint
    }

    // Soft centre lift, so the mark sits on paint that is not dead flat.
    Image {
        anchors.fill: parent
        source: Qt.resolvedUrl("images/backdrop.png")
        fillMode: Image.PreserveAspectCrop
        smooth: true
        asynchronous: true
        opacity: 0.9
    }

    // A band of light that never stops moving, so the wallpaper is always
    // animated even while the mark is at rest.
    Image {
        id: sheen
        width: Math.round(root.width * 0.9)
        height: Math.round(Math.max(root.height * 1.7, root.width * 0.9))
        x: Math.round(root.sheenX * root.width)
        y: Math.round((root.height - height) / 2)
        source: Qt.resolvedUrl("images/sheen.png")
        fillMode: Image.PreserveAspectCrop
        smooth: true
        asynchronous: true
        opacity: 0.05
        visible: root.width > 0
    }

    Image {
        id: mark
        width: Math.round(root.unit * 0.38)
        height: Math.round(width * (229.0 / 222.0))
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: -Math.round(root.unit * 0.075)
        source: Qt.resolvedUrl("images/mark.png")
        fillMode: Image.PreserveAspectFit
        smooth: true
        asynchronous: true
        transformOrigin: Item.Center
        opacity: root.reveal
        scale: (1.0 + (1.0 - root.reveal) * 0.05) * root.breath
    }

    Image {
        id: word
        width: Math.round(root.unit * 0.30)
        height: Math.round(width * (220.0 / 900.0))
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: mark.bottom
        anchors.topMargin: Math.round(root.unit * 0.028)
        source: Qt.resolvedUrl("images/wordmark.png")
        fillMode: Image.PreserveAspectFit
        smooth: true
        asynchronous: true
        opacity: root.wordReveal
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: word.bottom
        anchors.topMargin: Math.round(root.unit * 0.010)
        text: "VERSION 1.0.1"
        color: "#77818C"
        font.family: "Inter"
        font.pixelSize: Math.max(9, Math.round(root.unit * 0.0115))
        font.letterSpacing: Math.max(1, Math.round(root.unit * 0.0045))
        opacity: root.wordReveal
    }

    // 16 s cycle: rise, rest, fall, black.
    SequentialAnimation on reveal {
        running: root.width > 0
        loops: Animation.Infinite
        NumberAnimation { from: 0.0; to: 1.0; duration: 3400; easing.type: Easing.OutCubic }
        PauseAnimation { duration: 7000 }
        NumberAnimation { from: 1.0; to: 0.0; duration: 900; easing.type: Easing.InCubic }
        PauseAnimation { duration: 4700 }
    }

    SequentialAnimation on wordReveal {
        running: root.width > 0
        loops: Animation.Infinite
        PauseAnimation { duration: 2400 }
        NumberAnimation { from: 0.0; to: 1.0; duration: 1600; easing.type: Easing.OutCubic }
        PauseAnimation { duration: 6800 }
        NumberAnimation { from: 1.0; to: 0.0; duration: 800; easing.type: Easing.InCubic }
        PauseAnimation { duration: 4400 }
    }

    SequentialAnimation on breath {
        running: root.width > 0
        loops: Animation.Infinite
        NumberAnimation { from: 1.0; to: 1.022; duration: 7000; easing.type: Easing.InOutSine }
        NumberAnimation { from: 1.022; to: 1.0; duration: 7000; easing.type: Easing.InOutSine }
    }

    NumberAnimation on sheenX {
        running: root.width > 0
        from: -1.15
        to: 1.15
        duration: 24000
        loops: Animation.Infinite
        easing.type: Easing.Linear
    }
}
