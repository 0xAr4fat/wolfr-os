/***************************************************************************
* WOLF SDDM greeter, 1.0.1
*
* One mark, one card, one job: sign the user in. The black paper is plain,
* the mark is drawn once in the brand block, and the card never overlaps it.
***************************************************************************/

import QtQuick
import SddmComponents 2.0

Rectangle {
    id: root
    color: "#08090A"

    property string accent: config.accent ? config.accent : "#B9C2CC"
    property bool loggingIn: false
    property bool passwordVisible: false
    property string errorMessage: ""
    property string activeUser: ""
    property bool activeUserNeedsPassword: true

    TextConstants { id: textConstants }

    function pickUser() {
        if (userList.currentItem) {
            root.activeUser = userList.currentItem.userName
            root.activeUserNeedsPassword = userList.currentItem.needsPassword
        }
    }

    function doLogin() {
        if (root.loggingIn)
            return
        if (root.activeUser.length === 0) {
            root.errorMessage = "No user account is selected."
            return
        }
        if (root.activeUserNeedsPassword && passwordInput.text.length === 0) {
            root.errorMessage = "Enter your password to continue."
            passwordInput.forceActiveFocus()
            return
        }
        root.loggingIn = true
        root.errorMessage = ""
        sddm.login(root.activeUser, passwordInput.text,
                   sessionCombo.index >= 0 ? sessionCombo.index : 0)
    }

    // --- paper ------------------------------------------------------------
    Image {
        anchors.fill: parent
        source: config.background ? Qt.resolvedUrl(config.background) : ""
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
    }

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.00; color: "#E608090A" }
            GradientStop { position: 0.55; color: "#9908090A" }
            GradientStop { position: 1.00; color: "#F208090A" }
        }
    }

    // --- brand: the only mark on this screen ------------------------------
    Item {
        id: brand
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.margins: 52
        width: 260
        height: 46

        Image {
            id: brandLogo
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            width: 56
            height: 42
            source: config.logo ? Qt.resolvedUrl(config.logo) : ""
            fillMode: Image.PreserveAspectFit
            asynchronous: true
        }

        Column {
            anchors.left: brandLogo.right
            anchors.leftMargin: 14
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2

            Text {
                text: "WOLF"
                color: "#F4F6F8"
                font.family: "Noto Sans"
                font.pixelSize: 24
                font.weight: Font.Light
                font.letterSpacing: 7
            }

            Text {
                text: "1.0.1"
                color: "#8F9AA6"
                font.family: "Noto Sans"
                font.pixelSize: 9
                font.letterSpacing: 3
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
        timeFont.pixelSize: 38
        timeFont.weight: Font.Light
        dateFont.family: "Noto Sans"
        dateFont.pixelSize: 12
        dateFont.letterSpacing: 1
    }

    // --- sign-in card -----------------------------------------------------
    Rectangle {
        id: cardShadow
        anchors.fill: card
        anchors.margins: -8
        radius: 26
        color: "#55000000"
        opacity: card.opacity
        transform: Translate { x: cardShift.x; y: cardShift.y + 4 }
    }

    Rectangle {
        id: card
        width: Math.min(408, root.width * 0.40)
        height: Math.min(556, root.height - 80)
        anchors.right: parent.right
        anchors.rightMargin: Math.max(44, root.width * 0.055)
        anchors.verticalCenter: parent.verticalCenter
        radius: 18
        color: "#D90E0F11"
        border.width: 1
        border.color: "#33B9C2CC"
        opacity: 0
        transform: Translate { id: cardShift; y: 24 }

        Rectangle {
            anchors.top: parent.top
            anchors.topMargin: 26
            anchors.left: parent.left
            anchors.leftMargin: 28
            width: 26
            height: 2
            radius: 1
            color: root.accent
        }

        Column {
            id: content
            anchors.fill: parent
            anchors.margins: 28
            spacing: 9

            Text {
                width: parent.width
                text: "Sign in"
                color: "#F4F6F8"
                font.family: "Noto Sans"
                font.pixelSize: 25
                font.weight: Font.DemiBold
            }

            Item {
                id: userArea
                width: parent.width
                height: 84

                ListView {
                    id: userList
                    anchors.fill: parent
                    orientation: ListView.Horizontal
                    model: userModel
                    currentIndex: userModel.lastIndex >= 0 ? userModel.lastIndex : 0
                    spacing: 12
                    clip: true
                    focus: false
                    keyNavigationWraps: true

                    onCurrentItemChanged: root.pickUser()
                    Component.onCompleted: root.pickUser()

                    delegate: Item {
                        id: userDelegate
                        width: 72
                        height: 84
                        property string userName: model.name
                        property bool needsPassword: model.needsPassword
                        property string displayName: (model.realName && model.realName.length > 0) ? model.realName : model.name
                        property string avatarSource: (model.icon && model.icon.length > 0) ? model.icon : Qt.resolvedUrl("avatar.png")

                        Rectangle {
                            id: avatarFrame
                            width: 58
                            height: 58
                            radius: 29
                            anchors.horizontalCenter: parent.horizontalCenter
                            color: "#17191C"
                            border.width: userList.currentIndex === index ? 2 : 1
                            border.color: userList.currentIndex === index ? root.accent : "#2C3137"

                            Image {
                                anchors.fill: parent
                                anchors.margins: 2
                                source: userDelegate.avatarSource
                                fillMode: Image.PreserveAspectCrop
                                asynchronous: true
                                onStatusChanged: if (status === Image.Error) source = Qt.resolvedUrl("avatar.png")
                            }
                        }

                        Text {
                            anchors.top: avatarFrame.bottom
                            anchors.topMargin: 6
                            width: parent.width
                            horizontalAlignment: Text.AlignHCenter
                            text: userDelegate.displayName
                            color: userList.currentIndex === index ? "#F4F6F8" : "#98A3AE"
                            font.family: "Noto Sans"
                            font.pixelSize: 11
                            elide: Text.ElideRight
                            maximumLineCount: 1
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                userList.currentIndex = index
                                root.pickUser()
                                passwordInput.forceActiveFocus()
                            }
                        }
                    }

                    Keys.onLeftPressed: decrementCurrentIndex()
                    Keys.onRightPressed: incrementCurrentIndex()
                }
            }

            Text {
                width: parent.width
                height: 20
                text: root.activeUser.length > 0 ? root.activeUser : ""
                color: "#D7DEE6"
                font.family: "Noto Sans"
                font.pixelSize: 15
                font.weight: Font.Medium
                elide: Text.ElideRight
                verticalAlignment: Text.AlignVCenter
            }

            Rectangle {
                id: passwordBox
                width: parent.width
                height: 44
                radius: 9
                color: "#0B0C0E"
                border.width: 1
                border.color: passwordInput.activeFocus ? root.accent : "#2C3137"

                Behavior on border.color { ColorAnimation { duration: 150 } }

                TextInput {
                    id: passwordInput
                    focus: true
                    anchors.fill: parent
                    anchors.leftMargin: 14
                    anchors.rightMargin: passwordToggle.width + 16
                    verticalAlignment: TextInput.AlignVCenter
                    color: "#F4F6F8"
                    font.family: "Noto Sans"
                    font.pixelSize: 14
                    echoMode: root.passwordVisible ? TextInput.Normal : TextInput.Password
                    passwordCharacter: "●"
                    selectionColor: root.accent
                    selectByMouse: true
                    activeFocusOnPress: true
                    onAccepted: root.doLogin()
                }

                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 15
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Password"
                    color: "#5F6973"
                    font.family: "Noto Sans"
                    font.pixelSize: 13
                    visible: passwordInput.text.length === 0 && !passwordInput.activeFocus
                }

                Text {
                    id: passwordToggle
                    anchors.right: parent.right
                    anchors.rightMargin: 13
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.passwordVisible ? "Hide" : "Show"
                    color: "#98A3AE"
                    font.family: "Noto Sans"
                    font.pixelSize: 11

                    MouseArea {
                        anchors.fill: parent
                        anchors.margins: -6
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            root.passwordVisible = !root.passwordVisible
                            passwordInput.forceActiveFocus()
                        }
                    }
                }
            }

            Text {
                width: parent.width
                height: 14
                text: root.errorMessage
                color: "#E06C75"
                font.family: "Noto Sans"
                font.pixelSize: 11
                elide: Text.ElideRight
                visible: text.length > 0
                verticalAlignment: Text.AlignVCenter
            }

            Rectangle {
                id: loginButton
                width: parent.width
                height: 44
                radius: 9
                color: loginMouse.pressed ? "#9AA6B2" : (loginMouse.containsMouse ? "#D7DEE6" : root.accent)
                opacity: root.loggingIn ? 0.6 : 1
                border.width: activeFocus ? 2 : 0
                border.color: "#F4F6F8"
                focus: false
                activeFocusOnTab: true
                KeyNavigation.tab: sessionCombo

                Behavior on color { ColorAnimation { duration: 130 } }
                Behavior on opacity { NumberAnimation { duration: 150 } }

                Text {
                    anchors.centerIn: parent
                    text: root.loggingIn ? "Signing in…" : "Sign in"
                    color: "#08090A"
                    font.family: "Noto Sans"
                    font.pixelSize: 13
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
                color: "#23272C"
            }

            Item {
                width: parent.width
                height: 32

                Text {
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    text: "SESSION"
                    color: "#68727C"
                    font.family: "Noto Sans"
                    font.pixelSize: 9
                    font.letterSpacing: 2
                }

                Row {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 8

                    ComboBox {
                        id: sessionCombo
                        width: 148
                        height: 32
                        model: sessionModel
                        index: sessionModel.lastIndex >= 0 ? sessionModel.lastIndex : 0
                        color: "#0B0C0E"
                        borderColor: "#2C3137"
                        focusColor: root.accent
                        hoverColor: root.accent
                        textColor: "#D7DEE6"
                        menuColor: "#141518"
                        arrowColor: "#98A3AE"
                        arrowIcon: Qt.resolvedUrl("arrow-down.svg")
                        font.family: "Noto Sans"
                        font.pixelSize: 11
                        KeyNavigation.tab: layoutBox
                    }

                    LayoutBox {
                        id: layoutBox
                        width: 84
                        height: 32
                        color: "#0B0C0E"
                        borderColor: "#2C3137"
                        focusColor: root.accent
                        hoverColor: root.accent
                        textColor: "#D7DEE6"
                        menuColor: "#141518"
                        arrowColor: "#98A3AE"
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
                height: 30

                Row {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 8

                    Rectangle {
                        id: rebootButton
                        width: 84
                        height: 30
                        radius: 7
                        color: rebootMouse.containsMouse ? "#1C1F24" : "#121316"
                        border.width: 1
                        border.color: "#2C3137"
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
                        width: 84
                        height: 30
                        radius: 7
                        color: shutdownMouse.containsMouse ? "#1C1F24" : "#121316"
                        border.width: 1
                        border.color: "#2C3137"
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

    Text {
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.margins: 52
        text: "WOLF 1.0.1 · DEBIAN 13 · KDE PLASMA 6"
        color: "#5F6973"
        font.family: "Noto Sans"
        font.pixelSize: 10
        font.letterSpacing: 1
    }

    Text {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 52
        text: keyboard.capsLock ? "Caps Lock is on" : ""
        color: "#E3A64B"
        font.family: "Noto Sans"
        font.pixelSize: 11
        visible: text.length > 0
    }

    Connections {
        target: userList
        function onCurrentIndexChanged() {
            passwordInput.text = ""
            root.errorMessage = ""
            root.pickUser()
            passwordInput.forceActiveFocus()
        }
    }

    Connections {
        target: sddm
        function onLoginSucceeded() {
            root.loggingIn = true
        }
        function onLoginFailed() {
            root.loggingIn = false
            root.errorMessage = textConstants.loginFailed
            passwordInput.text = ""
            passwordInput.forceActiveFocus()
            shake.restart()
        }
        function onInformationMessage(message) {
            root.errorMessage = message
        }
    }

    SequentialAnimation {
        id: shake
        NumberAnimation { target: cardShift; property: "x"; to: -8; duration: 45 }
        NumberAnimation { target: cardShift; property: "x"; to: 8; duration: 55 }
        NumberAnimation { target: cardShift; property: "x"; to: -5; duration: 45 }
        NumberAnimation { target: cardShift; property: "x"; to: 5; duration: 45 }
        NumberAnimation { target: cardShift; property: "x"; to: 0; duration: 45 }
    }

    ParallelAnimation {
        id: intro
        NumberAnimation { target: card; property: "opacity"; from: 0; to: 1; duration: 600; easing.type: Easing.OutCubic }
        NumberAnimation { target: cardShift; property: "y"; from: 24; to: 0; duration: 680; easing.type: Easing.OutCubic }
    }

    Component.onCompleted: {
        intro.start()
        root.pickUser()
        passwordInput.forceActiveFocus()
    }
}
