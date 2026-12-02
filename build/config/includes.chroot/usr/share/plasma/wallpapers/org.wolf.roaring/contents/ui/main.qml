/* WOLF animated wallpaper: breathing wolf, roar rings, drifting embers. */
import QtQuick
import org.kde.plasma.plasmoid

WallpaperItem {
    id: root

    // Plasma hands plugins a bare Item in some shells; keep a safe size so the
    // centred wolf and the roar rings always resolve.
    implicitWidth: 1920
    implicitHeight: 1080

    Rectangle {
        anchors.fill: parent
        color: "#08090A"
    }

    Image {
        id: backdrop
        anchors.fill: parent
        source: Qt.resolvedUrl("images/backdrop.png")
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        opacity: 0.9
        scale: 1.04

        SequentialAnimation on scale {
            running: true
            loops: Animation.Infinite
            NumberAnimation { from: 1.04; to: 1.09; duration: 26000; easing.type: Easing.InOutSine }
            NumberAnimation { from: 1.09; to: 1.04; duration: 26000; easing.type: Easing.InOutSine }
        }
    }

    Image {
        id: wolf
        source: Qt.resolvedUrl("images/wolf.png")
        width: Math.max(64, Math.min(root.width, root.height)) * 0.46
        height: width * 0.75
        fillMode: Image.PreserveAspectFit
        anchors.centerIn: parent
        anchors.horizontalCenterOffset: -Math.min(root.width, root.height) * 0.02
        smooth: true

        SequentialAnimation on opacity {
            running: true
            loops: Animation.Infinite
            NumberAnimation { from: 0.88; to: 1.0; duration: 3200; easing.type: Easing.InOutSine }
            NumberAnimation { from: 1.0; to: 0.88; duration: 3200; easing.type: Easing.InOutSine }
        }

        SequentialAnimation on scale {
            running: true
            loops: Animation.Infinite
            NumberAnimation { from: 1.0; to: 1.035; duration: 4200; easing.type: Easing.InOutSine }
            NumberAnimation { from: 1.035; to: 1.0; duration: 4200; easing.type: Easing.InOutSine }
        }
    }

    Repeater {
        model: 3
        Rectangle {
            id: ring
            anchors.centerIn: wolf
            width: wolf.width * 0.86
            height: width
            radius: width / 2
            color: "transparent"
            border.width: 1
            border.color: "#99FFFFFF"
            opacity: 0
            scale: 0.7

            SequentialAnimation {
                running: true
                loops: Animation.Infinite
                PauseAnimation { duration: index * 1800 }
                ParallelAnimation {
                    NumberAnimation { target: ring; property: "scale"; from: 0.72; to: 1.7; duration: 5200; easing.type: Easing.OutCubic }
                    SequentialAnimation {
                        NumberAnimation { target: ring; property: "opacity"; from: 0.0; to: 0.42; duration: 700 }
                        NumberAnimation { target: ring; property: "opacity"; from: 0.42; to: 0.0; duration: 4500 }
                    }
                }
                PauseAnimation { duration: 0 }
            }
        }
    }

    Repeater {
        model: 44
        Rectangle {
            id: ember
            width: 1 + (index % 3)
            height: width
            radius: width / 2
            color: "#C9D1D9"
            opacity: 0
            x: ((index * 173) % 100) / 100.0 * root.width
            y: root.height * 0.18

            SequentialAnimation {
                running: true
                loops: Animation.Infinite
                PauseAnimation { duration: (index % 14) * 780 }
                ParallelAnimation {
                    NumberAnimation {
                        target: ember
                        property: "y"
                        from: root.height * 0.18
                        to: root.height * 0.92
                        duration: 13000 + (index % 7) * 1700
                        easing.type: Easing.Linear
                    }
                    SequentialAnimation {
                        NumberAnimation { target: ember; property: "opacity"; from: 0.0; to: 0.55; duration: 1800 }
                        NumberAnimation { target: ember; property: "opacity"; from: 0.55; to: 0.0; duration: 5200 }
                    }
                }
                PauseAnimation { duration: 900 }
            }
        }
    }

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#55000000" }
            GradientStop { position: 0.45; color: "#00000000" }
            GradientStop { position: 1.0; color: "#99000000" }
        }
    }
}