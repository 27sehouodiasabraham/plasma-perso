import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.plasma.plasmoid
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents
import "../code/util.js" as Util

// Page Wi-Fi : vrais réseaux détectés (nmcli), niveau de signal, connexion / mot de passe.
ColumnLayout {
    id: page

    property var backend
    signal back()

    property string expandedSsid: ""
    property string password: ""

    spacing: Kirigami.Units.smallSpacing
    clip: true

    // ---- En-tête ----
    RowLayout {
        Layout.fillWidth: true
        Layout.minimumWidth: 0

        PlasmaComponents.ToolButton {
            icon.name: "go-previous"
            onClicked: page.back()
        }
        QsLabel {
            text: "Wi-Fi"
            font.bold: true
            elide: Text.ElideRight
            Layout.fillWidth: true
            Layout.minimumWidth: 0
        }
        PlasmaComponents.BusyIndicator {
            visible: page.backend.wifiScanning
            running: visible
            Layout.preferredWidth: Kirigami.Units.iconSizes.smallMedium
            Layout.preferredHeight: Kirigami.Units.iconSizes.smallMedium
        }
        PlasmaComponents.ToolButton {
            icon.name: "view-refresh"
            enabled: page.backend.wifiEnabled
            onClicked: page.backend.refreshWifi(true)
        }
        PlasmaComponents.Switch {
            checked: page.backend.wifiEnabled
            onToggled: page.backend.setWifiEnabled(checked)
        }
    }

    QsLabel {
        Layout.fillWidth: true
        Layout.minimumWidth: 0
        visible: text.length > 0
        text: page.backend.wifiMessage
        color: Kirigami.Theme.negativeTextColor
        wrapMode: Text.Wrap
        maximumLineCount: 3
        elide: Text.ElideRight
        small: true
    }

    QsLabel {
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.minimumWidth: 0
        visible: !page.backend.wifiEnabled
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        wrapMode: Text.Wrap
        text: "Wi-Fi désactivé"
        opacity: 0.7
    }

    QsLabel {
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.minimumWidth: 0
        visible: page.backend.wifiEnabled && list.count === 0
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        wrapMode: Text.Wrap
        text: page.backend.wifiScanning ? "Recherche des réseaux…" : "Aucun réseau détecté"
        opacity: 0.7
    }

    // ---- Liste des réseaux ----
    ListView {
        id: list
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.minimumWidth: 0
        Layout.minimumHeight: 0
        visible: page.backend.wifiEnabled && count > 0
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        spacing: 2
        model: page.backend.wifiModel

        QQC2.ScrollBar.vertical: PlasmaComponents.ScrollBar {}

        delegate: ColumnLayout {
            id: row

            required property string ssid
            required property int strength
            required property string security
            required property string rate
            required property bool inUse
            required property bool secure
            required property bool saved

            readonly property bool expanded: page.expandedSsid === ssid
            readonly property bool busy: page.backend.wifiBusySsid === ssid

            width: ListView.view ? ListView.view.width : 0
            spacing: 2
            clip: true

            function activate() {
                if (inUse || busy) return;
                if (saved || !secure) {
                    page.expandedSsid = "";
                    page.backend.connectWifi(ssid, saved, secure, "");
                } else {
                    page.password = "";
                    page.expandedSsid = expanded ? "" : ssid;
                }
            }

            function connectWithPassword() {
                page.backend.connectWifi(ssid, false, true, page.password);
                page.expandedSsid = "";
                page.password = "";
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                clip: true
                implicitHeight: Math.max(Kirigami.Units.gridUnit * 2.6, wifiTextCol.implicitHeight + Kirigami.Units.smallSpacing * 2)
                radius: 6
                color: row.inUse ? Qt.alpha(Kirigami.Theme.highlightColor, 0.25)
                                 : (rowMouse.containsMouse ? Qt.alpha(Kirigami.Theme.textColor, 0.08) : "transparent")

                MouseArea {
                    id: rowMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: row.activate()
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: Kirigami.Units.smallSpacing * 2
                    anchors.rightMargin: Kirigami.Units.smallSpacing
                    spacing: Kirigami.Units.smallSpacing * 1.5

                    SignalBars {
                        level: Util.wifiLevel(row.strength)
                        Layout.alignment: Qt.AlignVCenter
                    }

                    ColumnLayout {
                        id: wifiTextCol
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        spacing: 0

                        QsLabel {
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            text: row.ssid
                            font.bold: row.inUse
                            maximumLineCount: 1
                            elide: Text.ElideRight
                        }
                        QsLabel {
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            text: (row.inUse ? "Connecté" : row.saved ? "Enregistré" : row.secure ? row.security : "Ouvert")
                                  + " · " + row.strength + " %"
                            opacity: 0.7
                            small: true
                            maximumLineCount: 1
                            elide: Text.ElideRight
                        }
                    }

                    PlasmaComponents.BusyIndicator {
                        visible: row.busy
                        running: visible
                        Layout.preferredWidth: Kirigami.Units.iconSizes.smallMedium
                        Layout.preferredHeight: Kirigami.Units.iconSizes.smallMedium
                    }

                    QsIcon {
                        visible: row.secure && !row.busy
                        source: "lock"
                        opacity: 0.7
                        Layout.preferredWidth: Kirigami.Units.iconSizes.small
                        Layout.preferredHeight: Kirigami.Units.iconSizes.small
                    }

                    PlasmaComponents.ToolButton {
                        visible: row.inUse
                        icon.name: "network-disconnect"
                        QQC2.ToolTip.text: "Se déconnecter"
                        QQC2.ToolTip.visible: hovered
                        onClicked: page.backend.disconnectWifi()
                    }
                    PlasmaComponents.ToolButton {
                        visible: row.saved && !row.inUse
                        icon.name: "edit-delete"
                        QQC2.ToolTip.text: "Oublier ce réseau"
                        QQC2.ToolTip.visible: hovered
                        onClicked: page.backend.forgetWifi(row.ssid)
                    }
                }
            }

            // Saisie du mot de passe (réseau sécurisé jamais utilisé)
            RowLayout {
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                Layout.leftMargin: Kirigami.Units.smallSpacing * 2
                Layout.rightMargin: Kirigami.Units.smallSpacing
                spacing: Kirigami.Units.smallSpacing
                visible: row.expanded

                PlasmaComponents.TextField {
                    id: pwField
                    Layout.fillWidth: true
                    Layout.minimumWidth: 0
                    echoMode: TextInput.Password
                    placeholderText: "Mot de passe"
                    text: page.password
                    onTextEdited: page.password = text
                    onAccepted: if (text.length > 0) row.connectWithPassword()
                    onVisibleChanged: if (visible) forceActiveFocus()
                }
                PlasmaComponents.Button {
                    text: "Connexion"
                    Layout.maximumWidth: Kirigami.Units.gridUnit * 7
                    enabled: page.password.length > 0
                    onClicked: row.connectWithPassword()
                }
            }
        }
    }

    PlasmaComponents.Button {
        Layout.fillWidth: true
        Layout.minimumWidth: 0
        clip: true
        icon.name: "configure"
        text: "Paramètres réseau…"
        flat: true
        onClicked: page.backend.openSettings("kcm_networkmanagement")
    }
}
