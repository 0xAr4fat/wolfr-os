/***************************************************************************
* WOLF SDDM greeter, 1.0.1
*
* One mark, one card, one job: sign the user in. The paper is plain black,
* the mark appears once in the brand block, the account chip wears the WOLF
* avatar, and the card holds a short form: account, password, one button and
* a quiet session line.
*
* The greeter never depends on SDDM having already discovered the live
* account. If the user model is empty it asks for the user name instead of
* dead-ending on a missing selection.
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

    // True when SDDM did not manage to enumerate any account. The live image
    // always has one user, so this only happens when the greeter started
    // before the account database was ready.
    readonly property bool manualAccount: userList.count === 0

    TextConstants { id: textConstants }

    // The user name is always read from the instantiated delegate, never from
    // the raw model. A delegate exists as soon as the list has one row, and
    // that is exactly when a login can happen.
    function pickUser() {
        var item = userList.currentItem
        if (!item && userList.count > 0)
            item = userList.itemAtIndex(userList.currentIndex >= 0 ? userList.currentIndex : 0)
        if (item) {
            var name = item.itemName
            if (name && name.length > 0) {
                root.activeUser = name
                root.errorMessage = ""
                return
            }
        }
        root.activeUser = userInput.text
        root.errorMessage = ""
    }

    function showError(message) {
        root.loggingIn = false
        root.errorMessage = message
        passwordInput.text = ""
        passwordInput.focus = true
    }

    function doLogin() {
        if (root.loggingIn)
            return
        var name = root.activeUser
        if (root.manualAccount)
            name = userInput.text
        else
            root.pickUser()
        name = root.activeUser
        if (!name || name.length === 0) {
            root.errorMessage = "Choose an account first."
            return
        }
        var password = passwordInput.text
        if (password.length === 0) {
            root.errorMessage = "Enter the password."
            passwordInput.focus = true
            return
        }
        root.errorMessage = ""
        root.loggingIn = true
        var index = sessionSelector.currentIndex >= 0 ? sessionSelector.currentIndex : 0
        sddm.login(name, password, index)
    }

    Connections {
        target: sddm

        function onLoginFailed() {
            root.showError("Wrong password. Try again.")
        }

        function onLoginSucceeded() {
            root.loggingIn = false
            root.errorMessage = ""
        }
    }

    // --- paper --------------------------------------------------------------
    Image {
        anchors.fill: parent
        source: config.background ? Qt.resolvedUrl(config.background) : ""
        fillMode: Image.PreserveAspectCrop
        smooth: true
        asynchronous: true
        opacity: 0.98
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

    // --- the card -----------------------------------------------------------
    Rectangle {
        id: card
        anchors.centerIn: parent
        width: 420
        height: content.implicitHeight + 72
        radius: 18
        color: "#111214"
        border.width: 1
        border.color: "#1F2126"

        Column {
            id: content
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 36
            spacing: 18

            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: "Sign in to WOLF"
                color: "#F4F6F8"
                font.family: "Noto Sans"
                font.pixelSize: 21
            }

            // Account row: one chip per account, with the WOLF avatar, or a
            // plain user name field if SDDM could not list any account.
            Item {
                id: accountArea
                width: parent.width
                height: root.manualAccount ? 46 : listRow.height

                TextField {
                    id: userInput
                    visible: root.manualAccount
                    width: parent.width
                    height: 46
                    text: "wolf"
                    placeholderText: "User name"
                    font.pixelSize: 14
                    onAccepted: passwordInput.focus = true
                    Keys.onDownPressed: passwordInput.focus = true
                }

                Row {
                    id: listRow
                    visible: !root.manualAccount
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: 18

                    ListView {
                        id: userList
                        visible: false
                        model: userModel
                        currentIndex: userModel.lastIndex >= 0 ? userModel.lastIndex : 0
                    }

                    Repeater {
                        model: userModel
                        delegate: Item {
                            id: userDelegate
                            width: 96
                            height: 118

                            readonly property string itemName: model.name !== undefined ? String(model.name) : ""
                            readonly property string avatarSource: (model.icon && model.icon.length > 0)
                                ? model.icon
                                : Qt.resolvedUrl("avatar.png")

                            Rectangle {
                                id: avatarFrame
                                anchors.horizontalCenter: parent.horizontalCenter
                                width: 58
                                height: 58
                                radius: 29
                                color: "#000000"
                                border.width: 2
                                border.color: root.activeUser === userDelegate.itemName ? root.accent : "#26282D"

                                Image {
                                    id: avatarImage
                                    anchors.fill: parent
                                    anchors.margins: 2
                                    source: userDelegate.avatarSource
                                    fillMode: Image.PreserveAspectCrop
                                    smooth: true
                                    asynchronous: true
                                    // Round crop without a shader: the frame's own
                                    // radius clips nothing, so the avatar keeps
                                    // its border and simply sits inside it.
                                    onStatusChanged: if (status === Image.Error) source = Qt.resolvedUrl("avatar.png")
                                }
                            }

                            Text {
                                anchors.top: avatarFrame.bottom
                                anchors.topMargin: 8
                                width: parent.width
                                horizontalAlignment: Text.AlignHCenter
                                text: userDelegate.itemName
                                color: root.activeUser === userDelegate.itemName ? "#F4F6F8" : "#8F9AA6"
                                font.family: "Noto Sans"
                                font.pixelSize: 12
                                elide: Text.ElideRight
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    root.activeUser = userDelegate.itemName
                                    root.errorMessage = ""
                                    userList.currentIndex = index
                                    passwordInput.focus = true
                                }
                            }
                        }
                    }
                }
            }

            TextField {
                id: passwordInput
                width: parent.width
                height: 46
                echoMode: root.passwordVisible ? TextInput.Normal : TextInput.Password
                placeholderText: "Password"
                font.pixelSize: 14
                focus: !root.manualAccount
                onAccepted: root.doLogin()
            }

            Text {
                width: parent.width
                visible: root.errorMessage.length > 0
                text: root.errorMessage
                color: "#E0736B"
                font.family: "Noto Sans"
                font.pixelSize: 12
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
            }

            Button {
                id: loginButton
                width: parent.width
                height: 44
                text: root.loggingIn ? "Signing in..." : "Sign in"
                font.pixelSize: 14
                enabled: !root.loggingIn
                onClicked: root.doLogin()
            }

            // One session, stated rather than asked: a drop-down for a single
            // entry is chrome. With more than one session installed it becomes
            // a real selector.
            Row {
                width: parent.width
                spacing: 8

                Text {
                    text: "Session"
                    color: "#6F7883"
                    font.family: "Noto Sans"
                    font.pixelSize: 11
                    anchors.verticalCenter: parent.verticalCenter
                }

                ComboBox {
                    id: sessionSelector
                    width: parent.width - 62
                    height: 30
                    visible: sessionModel.count > 1
                    model: sessionModel
                    index: sessionModel.lastIndex >= 0 ? sessionModel.lastIndex : 0
                    font.pixelSize: 11
                }

                Text {
                    visible: sessionModel.count <= 1
                    text: "KDE Plasma 6"
                    color: "#B9C2CC"
                    font.family: "Noto Sans"
                    font.pixelSize: 11
                    anchors.verticalCenter: parent.verticalCenter
                }
            }
        }
    }

    // --- quiet footer -------------------------------------------------------
    Row {
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.margins: 52
        spacing: 28

        Text {
            text: "Restart"
            color: "#6F7883"
            font.family: "Noto Sans"
            font.pixelSize: 12

            MouseArea {
                anchors.fill: parent
                anchors.margins: -6
                cursorShape: Qt.PointingHandCursor
                onClicked: sddm.reboot()
            }
        }

        Text {
            text: "Shut down"
            color: "#6F7883"
            font.family: "Noto Sans"
            font.pixelSize: 12

            MouseArea {
                anchors.fill: parent
                anchors.margins: -6
                cursorShape: Qt.PointingHandCursor
                onClicked: sddm.powerOff()
            }
        }
    }

    Text {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 52
        text: "WOLF 1.0.1  \u00b7  DEBIAN 13  \u00b7  KDE PLASMA 6"
        color: "#4B525A"
        font.family: "Noto Sans"
        font.pixelSize: 10
        font.letterSpacing: 2
    }

    Component.onCompleted: {
        if (!root.manualAccount && root.activeUser.length === 0)
            root.pickUser()
        if (!root.manualAccount)
            passwordInput.focus = true
    }

    onActiveUserChanged: {
        if (!root.manualAccount && root.activeUser.length === 0)
            Qt.callLater(root.pickUser)
    }
}
