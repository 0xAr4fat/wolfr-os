/***************************************************************************
 * WOLF SDDM greeter
 * Privacy-first login: user selection, strong-password prompt, session and
 * keyboard selection, power controls. No network calls, no telemetry.
 ***************************************************************************/

import QtQuick 2.15
import SddmComponents 2.0

Rectangle {
    id: root
    color: "#08090A"

    property string accent: config.accent ? config.accent : "#B9C2CC"
    property bool loggingIn: false
    property bool passwordVisible: false
    property string errorMessage: ""

    TextConstants { id: textConstants }

    function doLogin() {
        if (root.loggingIn)
            return;
        if (!userList.currentItem)
            return;
        if (userList.currentItem.needsPassword && passwordInput.text.length === 0) {
            root.errorMessage = "Enter your password.";
            passwordInput.forceActiveFocus();
            return;
        }
        root.loggingIn = true;
        root.errorMessage = "";
        sddm.login(userList.currentItem.userName, passwordInput.text, sessionCombo.index);
    }

    Image {
        id: background
        anchors.fill: parent
        source: config.background ? Qt.resolvedUrl(config.background) : ""
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        scale: 1.04

        NumberAnimation on scale {
            from: 1.04
            to: 1.10
            duration: 26000
            loops: Animation.Infinite
            easing.type: Easing.InOutSine
            running: true
        }
    }

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.00; color: "#E608090A" }
            GradientStop { position: 0.55; color: "#8808090A" }
            GradientStop { position: 1.00; color: "#F208090A" }
        }
    }
    Image {
        id: watermark
        source: Qt.resolvedUrl("logo-mark.png")
        width: Math.min(root.width * 0.46, root.height * 0.60)
        height: width * 0.75
        anchors.left: parent.left
        anchors.leftMargin: -root.width * 0.03
        anchors.verticalCenter: parent.verticalCenter
        fillMode: Image.PreserveAspectFit
        asynchronous: true
        opacity: 0.06

        SequentialAnimation on opacity {
            running: true
            loops: Animation.Infinite
            NumberAnimation { from: 0.05; to: 0.10; duration: 5200; easing.type: Easing.InOutSine }
            NumberAnimation { from: 0.10; to: 0.05; duration: 5200; easing.type: Easing.InOutSine }
        }
    }

    Image {
        id: haloRing
        source: Qt.resolvedUrl("ring.png")
        width: Math.min(root.width * 0.40, root.height * 0.56)
        height: width
        anchors.centerIn: watermark
        fillMode: Image.PreserveAspectFit
        asynchronous: true
        opacity: 0.20

        RotationAnimation on rotation {
            running: true
            loops: Animation.Infinite
            from: 0
            to: 360
            duration: 26000
        }
    }


    Item {
        id: brand
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.margins: 52
        width: 320
        height: 58
    Image {
        id: brandRing
        source: Qt.resolvedUrl("ring.png")
        width: 88
        height: 88
        anchors.centerIn: brandLogo
        fillMode: Image.PreserveAspectFit
        asynchronous: true
        opacity: 0.55

        RotationAnimation on rotation {
            running: true
            loops: Animation.Infinite
            from: 0
            to: 360
            duration: 18000
        }
    }

    Image {
        id: brandLogo
        source: config.logo ? Qt.resolvedUrl(config.logo) : ""
        width: 58
        height: 44
        fillMode: Image.PreserveAspectFit
        anchors.verticalCenter: parent.verticalCenter
        asynchronous: true

        SequentialAnimation on scale {
            running: true
            loops: Animation.Infinite
            NumberAnimation { from: 1.0; to: 1.035; duration: 2600; easing.type: Easing.InOutSine }
            NumberAnimation { from: 1.035; to: 1.0; duration: 2600; easing.type: Easing.InOutSine }
        }
    }

        Column {
            anchors.left: brandLogo.right
            anchors.leftMargin: 14
            anchors.verticalCenter: parent.verticalCenter
            spacing: 1

            Text {
                text: "WOLF"
                color: "#F4F6F8"
                font.family: "Noto Sans"
                font.pixelSize: 26
                font.weight: Font.Light
                font.letterSpacing: 7
            }

            Text {
                text: "PRIVATE BY DESIGN · 1.0.1"
                color: "#8F9AA6"
                font.family: "Noto Sans"
                font.pixelSize: 9
                font.letterSpacing: 4
            }
        }
    }

    Clock {
        id: clock
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: 52
        color: "#F4F6F8"
        timeFont.family: "Noto Sans"
        timeFont.pixelSize: 40
        timeFont.weight: Font.Light
        dateFont.family: "Noto Sans"
        dateFont.pixelSize: 12
        dateFont.letterSpacing: 1
    }

    Text {
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.margins: 52
        text: "WOLF 1.0.1   ·   DEBIAN 13   ·   KDE PLASMA 6"
        color: "#6F7984"
        font.family: "Noto Sans"
        font.pixelSize: 11
        font.letterSpacing: 1
    }

    Rectangle {
        id: cardShadow
        anchors.fill: card
        anchors.margins: -8
        radius: 28
        color: "#55000000"
        opacity: card.opacity
        transform: Translate { x: cardShift.x; y: cardShift.y + 4 }
    }

    Rectangle {
        id: card
        width: Math.min(430, root.width * 0.42)
        height: Math.min(566, root.height - 96)
        anchors.right: parent.right
        anchors.rightMargin: Math.max(48, root.width * 0.06)
        anchors.verticalCenter: parent.verticalCenter
        radius: 20
        color: "#D90E0F11"
        border.width: 1
        border.color: "#40B9C2CC"
        opacity: 0
        transform: Translate { id: cardShift; y: 28 }

        Rectangle {
            anchors.top: parent.top
            anchors.horizontalCenter: parent.horizontalCenter
            width: 84
            height: 3
            radius: 2
            color: root.accent
        }

        Column {
            id: content
            anchors.fill: parent
            anchors.margins: 30
            spacing: 11

            Text {
                width: parent.width
                text: "Welcome back"
                color: "#F4F6F8"
                font.family: "Noto Sans"
                font.pixelSize: 27
                font.weight: Font.DemiBold
                font.letterSpacing: 0.4
            }

            Text {
                width: parent.width
                text: "Sign in to WOLF"
                color: "#9AA6B2"
                font.family: "Noto Sans"
                font.pixelSize: 13
            }

            Item {
                id: userArea
                width: parent.width
                height: 96

                ListView {
                    id: userList
                    anchors.fill: parent
                    orientation: ListView.Horizontal
                    model: userModel
                    currentIndex: userModel.lastIndex >= 0 ? userModel.lastIndex : 0
                    spacing: 14
                    clip: true
                    focus: false
                    keyNavigationWraps: true

                    delegate: Item {
                        id: userDelegate
                        width: 78
                        height: 96
                        property string userName: model.name
                        property bool needsPassword: model.needsPassword
                        property string displayName: (model.realName && model.realName.length > 0) ? model.realName : model.name
                        property string avatarSource: (model.icon && model.icon.length > 0) ? model.icon : Qt.resolvedUrl("avatar.png")

                        Rectangle {
                            id: avatarFrame
                            width: 64
                            height: 64
                            radius: 32
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.top: parent.top
                            color: "#1A1D21"
                            border.width: userList.currentIndex === index ? 2 : 1
                            border.color: userList.currentIndex === index ? root.accent : "#30363D"

                            Image {
                                anchors.fill: parent
                                anchors.margins: 3
                                source: userDelegate.avatarSource
                                fillMode: Image.PreserveAspectCrop
                                asynchronous: true
                                onStatusChanged: if (status === Image.Error) source = Qt.resolvedUrl("avatar.png")
                            }
                        }

                        Text {
                            anchors.top: avatarFrame.bottom
                            anchors.topMargin: 7
                            width: parent.width
                            horizontalAlignment: Text.AlignHCenter
                            text: userDelegate.displayName
                            color: userList.currentIndex === index ? "#F4F6F8" : "#9AA6B2"
                            font.family: "Noto Sans"
                            font.pixelSize: 11
                            elide: Text.ElideRight
                            maximumLineCount: 1
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                userList.currentIndex = index;
                                userList.forceActiveFocus();
                                passwordInput.forceActiveFocus();
                            }
                        }
                    }

                    Keys.onLeftPressed: decrementCurrentIndex()
                    Keys.onRightPressed: incrementCurrentIndex()
                }
            }

            Text {
                width: parent.width
                height: 24
                text: userList.currentItem ? userList.currentItem.displayName : ""
                color: "#D7DEE6"
                font.family: "Noto Sans"
                font.pixelSize: 18
                font.weight: Font.Medium
                elide: Text.ElideRight
            }

            Text {
                width: parent.width
                text: "PASSWORD"
                color: "#8F9AA6"
                font.family: "Noto Sans"
                font.pixelSize: 9
                font.letterSpacing: 2
            }

            Rectangle {
                id: passwordBox
                width: parent.width
                height: 46
                radius: 10
                color: "#0E0F11"
                border.width: 1
                border.color: passwordInput.activeFocus ? root.accent : "#30363D"

                Behavior on border.color { ColorAnimation { duration: 160 } }

                TextInput {
                    id: passwordInput
                    focus: true
                    anchors.fill: parent
                    anchors.leftMargin: 16
                    anchors.rightMargin: passwordToggle.width + 18
                    verticalAlignment: TextInput.AlignVCenter
                    color: "#F4F6F8"
                    font.family: "Noto Sans"
                    font.pixelSize: 15
                    echoMode: root.passwordVisible ? TextInput.Normal : TextInput.Password
                    passwordCharacter: "●"
                    selectionColor: root.accent
                    selectByMouse: true
                    activeFocusOnPress: true
                    onAccepted: root.doLogin()
                }

                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 17
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Enter your password"
                    color: "#67717C"
                    font.family: "Noto Sans"
                    font.pixelSize: 14
                    visible: passwordInput.text.length === 0 && !passwordInput.activeFocus
                }

                Text {
                    id: passwordToggle
                    anchors.right: parent.right
                    anchors.rightMargin: 14
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.passwordVisible ? "Hide" : "Show"
                    color: "#9AA6B2"
                    font.family: "Noto Sans"
                    font.pixelSize: 11

                    MouseArea {
                        anchors.fill: parent
                        anchors.margins: -6
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            root.passwordVisible = !root.passwordVisible;
                            passwordInput.forceActiveFocus();
                        }
                    }
                }
            }

            Item {
                width: parent.width
                height: 18

                Text {
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.errorMessage
                    color: "#E06C75"
                    font.family: "Noto Sans"
                    font.pixelSize: 11
                    elide: Text.ElideRight
                    width: parent.width * 0.7
                    visible: text.length > 0
                }

                Text {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Caps Lock is on"
                    color: "#E3A64B"
                    font.family: "Noto Sans"
                    font.pixelSize: 11
                    visible: keyboard.capsLock
                }
            }

            Rectangle {
                id: loginButton
                width: parent.width
                height: 46
                radius: 10
                color: loginMouse.pressed ? "#9AA6B2" : (loginMouse.containsMouse ? "#D7DEE6" : root.accent)
                opacity: root.loggingIn ? 0.65 : 1
                border.width: activeFocus ? 2 : 0
                border.color: "#F4F6F8"
                focus: false
                activeFocusOnTab: true
                KeyNavigation.tab: sessionCombo

                Behavior on color { ColorAnimation { duration: 140 } }
                Behavior on opacity { NumberAnimation { duration: 160 } }

                Text {
                    anchors.centerIn: parent
                    text: root.loggingIn ? "Signing in…" : "Sign in"
                    color: "#08090A"
                    font.family: "Noto Sans"
                    font.pixelSize: 14
                    font.weight: Font.DemiBold
                    font.letterSpacing: 1
                }

                MouseArea {
                    id: loginMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    enabled: !root.loggingIn
                    onClicked: root.doLogin()
                }

                Keys.onReturnPressed: root.doLogin()
                Keys.onEnterPressed: root.doLogin()
                Keys.onSpacePressed: root.doLogin()
            }

            Rectangle {
                width: parent.width
                height: 1
                color: "#24282E"
            }

            Item {
                width: parent.width
                height: 36

                Text {
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    text: "SESSION"
                    color: "#6F7984"
                    font.family: "Noto Sans"
                    font.pixelSize: 9
                    font.letterSpacing: 2
                }

                Row {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 10

                    ComboBox {
                        id: sessionCombo
                        width: 150
                        height: 34
                        model: sessionModel
                        index: sessionModel.lastIndex >= 0 ? sessionModel.lastIndex : 0
                        color: "#0E0F11"
                        borderColor: "#30363D"
                        focusColor: root.accent
                        hoverColor: root.accent
                        textColor: "#D7DEE6"
                        menuColor: "#141518"
                        arrowColor: "#9AA6B2"
                        arrowIcon: Qt.resolvedUrl("arrow-down.svg")
                        font.family: "Noto Sans"
                        font.pixelSize: 11
                        KeyNavigation.tab: layoutBox
                    }

                    LayoutBox {
                        id: layoutBox
                        width: 86
                        height: 34
                        color: "#0E0F11"
                        borderColor: "#30363D"
                        focusColor: root.accent
                        hoverColor: root.accent
                        textColor: "#D7DEE6"
                        menuColor: "#141518"
                        arrowColor: "#9AA6B2"
                        arrowIcon: Qt.resolvedUrl("arrow-down.svg")
                        font.family: "Noto Sans"
                        font.pixelSize: 11
                        visible: keyboard.enabled && keyboard.layouts.length > 0
                        KeyNavigation.tab: rebootButton
                    }
                }
            }

            Item {
                width: parent.width
                height: 34

                Row {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 8

                    Rectangle {
                        id: rebootButton
                        width: 88
                        height: 32
                        radius: 8
                        color: rebootMouse.containsMouse ? "#1E2126" : "#141518"
                        border.width: 1
                        border.color: "#30363D"
                        visible: sddm.canReboot
                        focus: false
                        activeFocusOnTab: true
                        KeyNavigation.tab: shutdownButton

                        Text {
                            anchors.centerIn: parent
                            text: "Restart"
                            color: "#B9C2CC"
                            font.family: "Noto Sans"
                            font.pixelSize: 11
                        }

                        MouseArea {
                            id: rebootMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: sddm.reboot()
                        }
                    }

                    Rectangle {
                        id: shutdownButton
                        width: 88
                        height: 32
                        radius: 8
                        color: shutdownMouse.containsMouse ? "#1E2126" : "#141518"
                        border.width: 1
                        border.color: "#30363D"
                        visible: sddm.canPowerOff
                        focus: false
                        activeFocusOnTab: true
                        KeyNavigation.tab: userList

                        Text {
                            anchors.centerIn: parent
                            text: "Shut down"
                            color: "#B9C2CC"
                            font.family: "Noto Sans"
                            font.pixelSize: 11
                        }

                        MouseArea {
                            id: shutdownMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: sddm.powerOff()
                        }
                    }
                }
            }
        }
    }

    Connections {
        target: userList

        function onCurrentIndexChanged() {
            passwordInput.text = "";
            root.errorMessage = "";
            passwordInput.forceActiveFocus();
        }
    }

    Connections {
        target: sddm

        function onLoginSucceeded() {
            root.loggingIn = true;
        }

        function onLoginFailed() {
            root.loggingIn = false;
            root.errorMessage = textConstants.loginFailed;
            passwordInput.text = "";
            passwordInput.forceActiveFocus();
            shake.restart();
        }

        function onInformationMessage(message) {
            root.errorMessage = message;
        }
    }

    SequentialAnimation {
        id: shake
        NumberAnimation { target: cardShift; property: "x"; to: -9; duration: 45 }
        NumberAnimation { target: cardShift; property: "x"; to: 9; duration: 55 }
        NumberAnimation { target: cardShift; property: "x"; to: -6; duration: 45 }
        NumberAnimation { target: cardShift; property: "x"; to: 6; duration: 45 }
        NumberAnimation { target: cardShift; property: "x"; to: 0; duration: 45 }
    }

    ParallelAnimation {
        id: intro
        NumberAnimation { target: card; property: "opacity"; from: 0; to: 1; duration: 650; easing.type: Easing.OutCubic }
        NumberAnimation { target: cardShift; property: "y"; from: 28; to: 0; duration: 720; easing.type: Easing.OutCubic }
    }

    Component.onCompleted: {
        intro.start();
        passwordInput.forceActiveFocus();
    }
}