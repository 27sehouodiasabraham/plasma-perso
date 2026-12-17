import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import QtQuick.Effects
import org.kde.plasma.plasmoid
import org.kde.coreaddons as KCoreAddons
import org.kde.plasma.plasma5support as P5

Item {
    id: lockScreenRoot

    readonly property var cfg: Plasmoid.configuration

    function cfgStr(key, fallback) {
        if (cfg && cfg[key] !== undefined && cfg[key] !== null && String(cfg[key]).length > 0) {
            return String(cfg[key]);
        }
        return fallback;
    }

    function cfgVal(key, fallback) {
        if (cfg && cfg[key] !== undefined && cfg[key] !== null) {
            return cfg[key];
        }
        return fallback;
    }

    function resolveAsset(pathOrUrl) {
        var val = pathOrUrl ? String(pathOrUrl) : "";
        if (val.length === 0) return "";
        if (val.indexOf("://") !== -1 || val.indexOf("/") === 0) {
            return val;
        }
        return Qt.resolvedUrl(val);
    }

    // Arrière-plan transparent opaque (aucune image fixe)
    readonly property color backgroundTintColor: cfgStr("backgroundTintColor", "#050d10")
    readonly property real backgroundOpacity: Number(cfgVal("backgroundOpacity", 58)) / 100.0

    // Horloge & date
    readonly property bool showClock: Boolean(cfgVal("showClock", true))
    readonly property string timeFormat: cfgStr("timeFormat", "HH:mm")
    readonly property string dateFormat: cfgStr("dateFormat", "dd.MM.yyyy")
    readonly property int clockSize: Number(cfgVal("clockSize", 68))
    readonly property int dateSize: Number(cfgVal("dateSize", 18))
    readonly property int clockTopRatio: Number(cfgVal("clockTopRatio", 27))

    // Profil & avatar utilisateur (photo système, sinon assets/default-avatar.jpg)
    readonly property string userNameOverride: cfg && cfg.userNameOverride ? String(cfg.userNameOverride) : ""
    readonly property string avatarOverride: cfg && cfg.avatarOverride ? String(cfg.avatarOverride) : ""
    readonly property int avatarSize: Number(cfgVal("avatarSize", 100))
    readonly property url defaultAvatarUrl: Qt.resolvedUrl("assets/default-avatar.jpg")

    // Carte & mot de passe
    readonly property string passwordPlaceholder: cfgStr("passwordPlaceholder", "Пароль")
    readonly property string demoPassword: cfg && cfg.demoPassword ? String(cfg.demoPassword) : ""
    readonly property color accentColor: cfgStr("accentColor", "#45d0db")
    readonly property color cardBgColor: cfgStr("cardBgColor", "#586a74")
    readonly property real cardOpacity: Number(cfgVal("cardOpacity", 44)) / 100.0
    readonly property int cardRadius: Number(cfgVal("cardRadius", 16))
    readonly property int cardWidth: Number(cfgVal("cardWidth", 320))

    readonly property bool showPowerButton: Boolean(cfgVal("showPowerButton", true))

    // Informations de l'utilisateur système
    KCoreAddons.KUser {
        id: systemUser
    }

    readonly property string displayName: {
        if (userNameOverride.length > 0) return userNameOverride;
        if (systemUser.fullName && systemUser.fullName.length > 0) return systemUser.fullName;
        if (systemUser.loginName && systemUser.loginName.length > 0) return systemUser.loginName;
        return "Andrii";
    }

    readonly property url effectiveAvatarUrl: {
        if (avatarOverride.length > 0) {
            return resolveAsset(avatarOverride);
        }
        var sysFace = systemUser.faceIconUrl ? String(systemUser.faceIconUrl) : "";
        if (sysFace.length > 0) {
            return systemUser.faceIconUrl;
        }
        return defaultAvatarUrl;
    }

    // Exécution des actions système d'alimentation
    P5.DataSource {
        id: execSource
        engine: "executable"
        connectedSources: []
        onNewData: function(sourceName, data) {
            disconnectSource(sourceName);
        }
        function runCmd(cmd) {
            connectSource(cmd);
        }
    }

    // Heure courante
    property date currentDateTime: new Date()
    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: lockScreenRoot.currentDateTime = new Date()
    }

    // État du verrouillage
    property bool unlocked: false
    property string statusMessage: ""
    property bool isError: false

    function submitPassword() {
        statusMessage = "";
        isError = false;

        if (demoPassword.length > 0 && passwordInput.text !== demoPassword) {
            isError = true;
            statusMessage = qsTr("Mot de passe incorrect");
            passwordInput.text = "";
            passwordInput.forceActiveFocus();
            shakeAnim.restart();
            return;
        }

        unlocked = true;
        passwordInput.text = "";
        powerMenu.opened = false;
    }

    function relock() {
        unlocked = false;
        isError = false;
        statusMessage = "";
        passwordInput.text = "";
        passwordInput.forceActiveFocus();
    }

    Component.onCompleted: {
        passwordInput.forceActiveFocus();
    }

    // ==================== ARRIÈRE-PLAN TRANSPARENT OPAQUE ====================
    Rectangle {
        anchors.fill: parent
        color: Qt.rgba(
            lockScreenRoot.backgroundTintColor.r,
            lockScreenRoot.backgroundTintColor.g,
            lockScreenRoot.backgroundTintColor.b,
            lockScreenRoot.backgroundOpacity
        )
    }

    // ==================== HORLOGE & DATE ====================
    Column {
        id: clockBlock
        visible: !lockScreenRoot.unlocked && lockScreenRoot.showClock
        anchors.horizontalCenter: parent.horizontalCenter
        y: Math.round(parent.height * (lockScreenRoot.clockTopRatio / 100.0))
        spacing: 2

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatTime(lockScreenRoot.currentDateTime, lockScreenRoot.timeFormat)
            color: "#ffffff"
            font.pixelSize: lockScreenRoot.clockSize
            font.weight: Font.Bold
            font.letterSpacing: -0.5
            renderType: Text.NativeRendering
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatDate(lockScreenRoot.currentDateTime, lockScreenRoot.dateFormat)
            color: "#f2f7f8"
            font.pixelSize: lockScreenRoot.dateSize
            font.weight: Font.DemiBold
            font.letterSpacing: 0.4
            renderType: Text.NativeRendering
        }
    }

    // ==================== CARTE GLASSMORPHIQUE CENTRALE ====================
    Item {
        id: cardWrapper
        visible: !lockScreenRoot.unlocked
        width: lockScreenRoot.cardWidth
        height: loginCard.height
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: clockBlock.visible ? clockBlock.bottom : undefined
        anchors.topMargin: clockBlock.visible ? Math.round(lockScreenRoot.avatarSize * 0.56) + 28 : 0
        anchors.verticalCenter: clockBlock.visible ? undefined : parent.verticalCenter

        SequentialAnimation {
            id: shakeAnim
            NumberAnimation { target: cardWrapper; property: "anchors.horizontalCenterOffset"; to: -10; duration: 45 }
            NumberAnimation { target: cardWrapper; property: "anchors.horizontalCenterOffset"; to: 10; duration: 45 }
            NumberAnimation { target: cardWrapper; property: "anchors.horizontalCenterOffset"; to: -7; duration: 45 }
            NumberAnimation { target: cardWrapper; property: "anchors.horizontalCenterOffset"; to: 7; duration: 45 }
            NumberAnimation { target: cardWrapper; property: "anchors.horizontalCenterOffset"; to: 0; duration: 45 }
        }

        Rectangle {
            id: loginCard
            width: lockScreenRoot.cardWidth
            height: cardContent.implicitHeight + Math.round(lockScreenRoot.avatarSize / 2) + 34
            radius: lockScreenRoot.cardRadius
            color: Qt.rgba(
                lockScreenRoot.cardBgColor.r,
                lockScreenRoot.cardBgColor.g,
                lockScreenRoot.cardBgColor.b,
                lockScreenRoot.cardOpacity
            )
            border.color: Qt.rgba(1, 1, 1, 0.16)
            border.width: 1

            Column {
                id: cardContent
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                anchors.leftMargin: 22
                anchors.rightMargin: 22
                anchors.bottomMargin: 22
                spacing: 14

                Text {
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    text: lockScreenRoot.displayName
                    color: "#f4f8f9"
                    font.pixelSize: 16
                    font.weight: Font.Medium
                    elide: Text.ElideRight
                }

                Rectangle {
                    id: inputPill
                    width: parent.width
                    height: 44
                    radius: height / 2
                    color: Qt.rgba(0.05, 0.10, 0.13, 0.62)
                    border.width: 1.5
                    border.color: lockScreenRoot.isError
                        ? "#f87171"
                        : (passwordInput.activeFocus
                            ? lockScreenRoot.accentColor
                            : Qt.rgba(lockScreenRoot.accentColor.r, lockScreenRoot.accentColor.g, lockScreenRoot.accentColor.b, 0.85))

                    Behavior on border.color { ColorAnimation { duration: 150 } }

                    TextInput {
                        id: passwordInput
                        anchors.left: parent.left
                        anchors.right: submitBtn.left
                        anchors.top: parent.top
                        anchors.bottom: parent.bottom
                        anchors.leftMargin: 18
                        anchors.rightMargin: 10
                        verticalAlignment: TextInput.AlignVCenter
                        echoMode: TextInput.Password
                        passwordCharacter: "•"
                        color: "#ffffff"
                        selectionColor: lockScreenRoot.accentColor
                        font.pixelSize: 15
                        clip: true

                        Keys.onReturnPressed: lockScreenRoot.submitPassword()
                        Keys.onEnterPressed: lockScreenRoot.submitPassword()

                        Text {
                            anchors.fill: parent
                            verticalAlignment: TextInput.AlignVCenter
                            text: lockScreenRoot.passwordPlaceholder
                            color: "#9db3bc"
                            font.pixelSize: 15
                            visible: passwordInput.text.length === 0
                        }
                    }

                    Rectangle {
                        id: submitBtn
                        width: 34
                        height: 34
                        radius: 17
                        anchors.right: parent.right
                        anchors.rightMargin: 5
                        anchors.verticalCenter: parent.verticalCenter
                        color: submitMouse.pressed
                            ? Qt.darker(lockScreenRoot.accentColor, 1.15)
                            : (submitMouse.containsMouse
                                ? Qt.lighter(lockScreenRoot.accentColor, 1.1)
                                : lockScreenRoot.accentColor)

                        Behavior on color { ColorAnimation { duration: 120 } }

                        Canvas {
                            anchors.centerIn: parent
                            width: 16
                            height: 16
                            onPaint: {
                                var ctx = getContext("2d");
                                ctx.clearRect(0, 0, width, height);
                                ctx.strokeStyle = "#ffffff";
                                ctx.lineWidth = 1.8;
                                ctx.lineCap = "round";
                                ctx.lineJoin = "round";

                                ctx.beginPath();
                                ctx.moveTo(8.5, 3);
                                ctx.lineTo(13, 3);
                                ctx.lineTo(13, 13);
                                ctx.lineTo(8.5, 13);
                                ctx.stroke();

                                ctx.beginPath();
                                ctx.moveTo(2.5, 8);
                                ctx.lineTo(10, 8);
                                ctx.moveTo(7.2, 5.2);
                                ctx.lineTo(10, 8);
                                ctx.lineTo(7.2, 10.8);
                                ctx.stroke();
                            }
                        }

                        MouseArea {
                            id: submitMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: lockScreenRoot.submitPassword()
                        }
                    }
                }

                Text {
                    visible: lockScreenRoot.statusMessage.length > 0
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    text: lockScreenRoot.statusMessage
                    color: lockScreenRoot.isError ? "#fca5a5" : "#bae6fd"
                    font.pixelSize: 12
                    wrapMode: Text.WordWrap
                }
            }
        }

        // ==================== AVATAR CIRCULAIRE CHEVAUCHANT ====================
        Item {
            id: avatarContainer
            width: lockScreenRoot.avatarSize
            height: lockScreenRoot.avatarSize
            anchors.horizontalCenter: loginCard.horizontalCenter
            anchors.verticalCenter: loginCard.top

            Item {
                id: avatarCircleMask
                anchors.fill: parent
                visible: false
                layer.enabled: true
                Rectangle {
                    anchors.fill: parent
                    radius: width / 2
                    color: "white"
                }
            }

            Image {
                id: avatarImg
                anchors.fill: parent
                source: lockScreenRoot.effectiveAvatarUrl
                fillMode: Image.PreserveAspectCrop
                smooth: true
                visible: false
                onStatusChanged: {
                    if (status === Image.Error && source !== lockScreenRoot.defaultAvatarUrl) {
                        source = lockScreenRoot.defaultAvatarUrl;
                    }
                }
            }

            MultiEffect {
                anchors.fill: avatarImg
                source: avatarImg
                maskEnabled: true
                maskSource: avatarCircleMask
            }

            Rectangle {
                anchors.fill: parent
                radius: width / 2
                color: "transparent"
                border.color: Qt.rgba(lockScreenRoot.accentColor.r, lockScreenRoot.accentColor.g, lockScreenRoot.accentColor.b, 0.85)
                border.width: 2
            }
        }
    }

    // ==================== BOUTON ALIMENTATION BAS DROITE ====================
    Rectangle {
        id: powerBtn
        visible: !lockScreenRoot.unlocked && lockScreenRoot.showPowerButton
        width: 44
        height: 44
        radius: 22
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.rightMargin: 24
        anchors.bottomMargin: 24
        color: powerMouse.containsMouse
            ? Qt.rgba(lockScreenRoot.accentColor.r, lockScreenRoot.accentColor.g, lockScreenRoot.accentColor.b, 0.22)
            : Qt.rgba(0.04, 0.09, 0.11, 0.55)
        border.width: 1.5
        border.color: Qt.rgba(lockScreenRoot.accentColor.r, lockScreenRoot.accentColor.g, lockScreenRoot.accentColor.b, 0.72)

        Behavior on color { ColorAnimation { duration: 140 } }

        Canvas {
            anchors.centerIn: parent
            width: 20
            height: 20
            onPaint: {
                var ctx = getContext("2d");
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = "#f2f8f9";
                ctx.lineWidth = 1.8;
                ctx.lineCap = "round";

                ctx.beginPath();
                ctx.arc(10, 10.5, 6.2, -Math.PI * 0.32, Math.PI * 1.32, false);
                ctx.stroke();

                ctx.beginPath();
                ctx.moveTo(10, 3);
                ctx.lineTo(10, 9.2);
                ctx.stroke();
            }
        }

        MouseArea {
            id: powerMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: powerMenu.opened = !powerMenu.opened
        }
    }

    PowerMenu {
        id: powerMenu
        accentColor: lockScreenRoot.accentColor
        onSuspendRequested: execSource.runCmd("systemctl suspend")
        onRebootRequested: execSource.runCmd("systemctl reboot")
        onShutdownRequested: execSource.runCmd("systemctl poweroff")
    }

    // ==================== ÉTAT DÉVERROUILLÉ ====================
    Rectangle {
        visible: lockScreenRoot.unlocked
        anchors.centerIn: parent
        width: 300
        height: unlockedCol.implicitHeight + 48
        radius: 16
        color: Qt.rgba(0.06, 0.11, 0.14, 0.88)
        border.color: Qt.rgba(1, 1, 1, 0.16)
        border.width: 1

        Column {
            id: unlockedCol
            anchors.centerIn: parent
            width: parent.width - 40
            spacing: 14

            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: qsTr("Session déverrouillée")
                color: "#ffffff"
                font.pixelSize: 17
                font.weight: Font.DemiBold
            }

            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: lockScreenRoot.displayName
                color: "#9db3bc"
                font.pixelSize: 14
            }

            Rectangle {
                width: 180
                height: 38
                radius: 19
                anchors.horizontalCenter: parent.horizontalCenter
                color: lockScreenRoot.accentColor

                Text {
                    anchors.centerIn: parent
                    text: qsTr("Re-verrouiller")
                    color: "#061014"
                    font.pixelSize: 13
                    font.weight: Font.Bold
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: lockScreenRoot.relock()
                }
            }
        }
    }
}
