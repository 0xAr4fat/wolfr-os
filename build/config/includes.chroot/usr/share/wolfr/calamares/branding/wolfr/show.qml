import QtQuick 2.0
import calamares.slideshow 1.0

Presentation
{
    id: presentation

    Timer {
        interval: 16000
        repeat: true
        running: true
        onTriggered: presentation.goToNextSlide()
    }

    Slide {
        Image {
            id: background1
            source: "slide1.png"
            width: 560; height: 315
            fillMode: Image.PreserveAspectCrop
            anchors.centerIn: parent
        }
        Text {
            anchors.horizontalCenter: background1.horizontalCenter
            anchors.top: background1.bottom
            anchors.topMargin: 14
            text: qsTr("WOLFR OS is built for privacy, security and low memory use.<br/>" +
                  "KDE Plasma 6, Debian 13 and a hardened default firewall.")
            textFormat: Text.RichText
            wrapMode: Text.WordWrap
            width: 620
            horizontalAlignment: Text.AlignHCenter
            color: "#243447"
            font.pixelSize: 15
        }
    }

    Slide {
        Image {
            id: background2
            source: "slide2.png"
            width: 560; height: 315
            fillMode: Image.PreserveAspectCrop
            anchors.centerIn: parent
        }
        Text {
            anchors.horizontalCenter: background2.horizontalCenter
            anchors.top: background2.bottom
            anchors.topMargin: 14
            text: qsTr("Encrypted disk, strong password policy, local DNS and no telemetry.<br/>" +
                  "Your files stay yours. The installer copies this live system to disk.")
            textFormat: Text.RichText
            wrapMode: Text.WordWrap
            width: 620
            horizontalAlignment: Text.AlignHCenter
            color: "#243447"
            font.pixelSize: 15
        }
    }
}
