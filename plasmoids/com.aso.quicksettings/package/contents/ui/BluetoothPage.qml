import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.plasma.plasmoid
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents
import "../code/util.js" as Util

// Page Bluetooth : appareils réels (bluetoothctl), état connecté, batterie, niveau de signal (RSSI).
ColumnLayout {
    id: page

    property var backend
    signal back()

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
            text: "Bluetooth"
            font.bold: true
            elide: Text.ElideRight
            Layout.fillWidth: true
            Layout.minimumWidth: 0
        }
        PlasmaComponents.BusyIndicator {
            visible: page.backend.btScanning
            running: visible
            Layout.preferredWidth: Kirigami.Units.iconSizes.smallMedium
            Layout.preferredHeight: Kirigami.Units.iconSizes.smallMedium
        }
        PlasmaComponents.ToolButton {
            icon.name: "view-refresh"
            enabled: page.backend.btPowered && !page.backend.btScanning
            QQC2.ToolTip.text: "Rechercher des appareils (8 s)"
            QQC2.ToolTip.visible: hovered
            onClicked: page.backend.refreshBluetooth(true)
        }
        PlasmaComponents.Switch {
            enabled: page.backend.btPresent
            checked: page.backend.btPowered
            onToggled: page.backend.setBtPowered(checked)
        }
    }

    QsLabel {
        Layout.fillWidth: true
        Layout.minimumWidth: 0
        visible: text.length > 0
        text: page.backend.btMessage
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
        visible: !page.backend.btPresent || !page.backend.btPowered
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        wrapMode: Text.Wrap
        text: page.backend.btPresent ? "Bluetooth désactivé" : "Aucun adaptateur Bluetooth détecté"
        opacity: 0.7
    }

    QsLabel {
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.minimumWidth: 0
        visible: page.backend.btPowered && list.count === 0
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        wrapMode: Text.Wrap
        text: page.backend.btScanning ? "Recherche d'appareils…" : "Aucun appareil. Lancez une recherche (↻)."
        opacity: 0.7
    }

    // ---- Liste des appareils ----
    ListView {
        id: list
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.minimumWidth: 0
        Layout.minimumHeight: 0
        visible: page.backend.btPowered && count > 0
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        spacing: 2
        model: page.backend.btModel

        QQC2.ScrollBar.vertical: PlasmaComponents.ScrollBar {}

        delegate: Rectangle {
            id: row

            required property string mac
            required property string name
            required property string icon
            required property bool paired
            required property bool connected
            required property int rssi
            required property int battery

            readonly property bool busy: page.backend.btBusyMac === mac

            width: ListView.view ? ListView.view.width : 0
            clip: true
            implicitHeight: Math.max(Kirigami.Units.gridUnit * 2.8, btTextCol.implicitHeight + Kirigami.Units.smallSpacing * 2)
            radius: 6
            color: connected ? Qt.alpha(Kirigami.Theme.highlightColor, 0.25)
                             : (rowMouse.containsMouse ? Qt.alpha(Kirigami.Theme.textColor, 0.08) : "transparent")

            MouseArea {
                id: rowMouse
                anchors.fill: parent
                hoverEnabled: true
                onClicked: {
                    if (row.busy) return;
                    if (row.connected) page.backend.disconnectBt(row.mac);
                    else page.backend.connectBt(row.mac, row.paired);
                }
            }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: Kirigami.Units.smallSpacing * 2
                anchors.rightMargin: Kirigami.Units.smallSpacing
                spacing: Kirigami.Units.smallSpacing * 1.5

                QsIcon {
                    source: row.icon.length > 0 ? row.icon : "network-bluetooth"
                    Layout.preferredWidth: Kirigami.Units.iconSizes.medium
                    Layout.preferredHeight: Kirigami.Units.iconSizes.medium
                    Layout.alignment: Qt.AlignVCenter
                }

                ColumnLayout {
                    id: btTextCol
                    Layout.fillWidth: true
                    Layout.minimumWidth: 0
                    spacing: 0

                    QsLabel {
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        text: row.name
                        font.bold: row.connected
                        maximumLineCount: 1
                        elide: Text.ElideRight
                    }
                    QsLabel {
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        text: (row.connected ? "Connecté" : row.paired ? "Appairé" : "Disponible")
                              + (row.battery >= 0 ? " · Batterie " + row.battery + " %" : "")
                              + (row.rssi > -999 ? " · " + row.rssi + " dBm" : "")
                        opacity: 0.7
                        small: true
                        maximumLineCount: 1
                        elide: Text.ElideRight
                    }
                }

                SignalBars {
                    visible: row.rssi > -999
                    level: Util.rssiLevel(row.rssi)
                    Layout.alignment: Qt.AlignVCenter
                }

                PlasmaComponents.BusyIndicator {
                    visible: row.busy
                    running: visible
                    Layout.preferredWidth: Kirigami.Units.iconSizes.smallMedium
                    Layout.preferredHeight: Kirigami.Units.iconSizes.smallMedium
                }

                PlasmaComponents.ToolButton {
                    visible: row.paired && !row.connected && !row.busy
                    icon.name: "edit-delete"
                    QQC2.ToolTip.text: "Oublier cet appareil"
                    QQC2.ToolTip.visible: hovered
                    onClicked: page.backend.removeBt(row.mac)
                }
            }
        }
    }

    PlasmaComponents.Button {
        Layout.fillWidth: true
        Layout.minimumWidth: 0
        clip: true
        icon.name: "configure"
        text: "Paramètres Bluetooth…"
        flat: true
        onClicked: page.backend.openSettings("kcm_bluetooth")
    }
}
