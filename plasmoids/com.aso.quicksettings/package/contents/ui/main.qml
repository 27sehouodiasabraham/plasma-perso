import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami
import "../code/util.js" as Util

PlasmoidItem {
    id: root

    // Moteur unique (état réel du système) partagé par toutes les vues.
    Backend {
        id: qs
        active: root.expanded
    }

    preferredRepresentation: compactRepresentation

    toolTipMainText: "Réglages rapides"
    toolTipSubText: {
        var lines = [];
        if (qs.hasBattery) lines.push("Batterie : " + qs.batteryLevel + " %" + (qs.batteryCharging ? " (en charge)" : ""));
        lines.push("Volume : " + (qs.muted ? "muet" : qs.volume + " %"));
        lines.push("Wi-Fi : " + (!qs.wifiEnabled ? "désactivé" : qs.wifiConnected ? qs.wifiSsid : "non connecté"));
        lines.push("Bluetooth : " + (!qs.btPowered ? "désactivé" : qs.btConnectedCount + " connecté(s)"));
        return lines.join("\n");
    }

    // =====================================================================
    // Représentation compacte (dans le panneau)
    // =====================================================================
    compactRepresentation: MouseArea {
        id: compact

        readonly property bool vertical: Plasmoid.formFactor === PlasmaCore.Types.Vertical

        acceptedButtons: Qt.LeftButton | Qt.MiddleButton
        hoverEnabled: true

        Layout.minimumWidth: grid.implicitWidth + Kirigami.Units.smallSpacing * 2
        Layout.minimumHeight: grid.implicitHeight + Kirigami.Units.smallSpacing
        Layout.preferredWidth: Layout.minimumWidth
        Layout.preferredHeight: Layout.minimumHeight

        onClicked: mouse => {
            if (mouse.button === Qt.MiddleButton) qs.toggleMute();
            else root.expanded = !root.expanded;
        }
        onWheel: wheel => {
            qs.setVolume(qs.volume + (wheel.angleDelta.y > 0 ? 5 : -5));
            wheel.accepted = true;
        }

        GridLayout {
            id: grid
            anchors.centerIn: parent
            flow: compact.vertical ? GridLayout.TopToBottom : GridLayout.LeftToRight
            rowSpacing: Kirigami.Units.smallSpacing
            columnSpacing: Kirigami.Units.smallSpacing

            QsIcon {
                source: qs.ethernetConnected && !qs.wifiConnected
                        ? "network-wired-activated"
                        : Util.wifiIcon(qs.wifiEnabled, qs.wifiConnected, qs.wifiSignal)
                Layout.preferredWidth: Kirigami.Units.iconSizes.smallMedium
                Layout.preferredHeight: Kirigami.Units.iconSizes.smallMedium
            }
            QsIcon {
                visible: qs.btPowered
                source: "network-bluetooth-activated"
                Layout.preferredWidth: Kirigami.Units.iconSizes.smallMedium
                Layout.preferredHeight: Kirigami.Units.iconSizes.smallMedium
            }
            QsIcon {
                source: Util.volumeIcon(qs.volume, qs.muted)
                Layout.preferredWidth: Kirigami.Units.iconSizes.smallMedium
                Layout.preferredHeight: Kirigami.Units.iconSizes.smallMedium
            }
            RowLayout {
                spacing: 2
                QsIcon {
                    source: Util.batteryIcon(qs.batteryLevel, qs.batteryCharging, qs.hasBattery)
                    tint: (qs.hasBattery && qs.batteryLevel <= 15 && !qs.batteryCharging)
                          ? Kirigami.Theme.negativeTextColor : Kirigami.Theme.textColor
                    Layout.preferredWidth: Kirigami.Units.iconSizes.smallMedium
                    Layout.preferredHeight: Kirigami.Units.iconSizes.smallMedium
                }
                PlasmaComponents.Label {
                    visible: qs.hasBattery && !compact.vertical
                    text: qs.batteryLevel + "%"
                    font.pixelSize: Kirigami.Theme.smallFont.pixelSize
                }
            }
        }
    }

    // =====================================================================
    // Représentation complète (popup)
    // =====================================================================
    fullRepresentation: Item {
        id: full

        Layout.minimumWidth: Kirigami.Units.gridUnit * 20
        Layout.preferredWidth: Kirigami.Units.gridUnit * 22
        Layout.minimumHeight: Kirigami.Units.gridUnit * 24
        Layout.preferredHeight: Kirigami.Units.gridUnit * 27

        // Retour à la page principale quand le popup se ferme.
        Connections {
            target: root
            function onExpandedChanged() {
                if (!root.expanded) stack.currentIndex = 0;
            }
        }

        // Rafraîchissement périodique de la page ouverte (Wi-Fi : nouveau scan ; Bluetooth : relecture).
        Timer {
            interval: 12000
            repeat: true
            running: root.expanded && stack.currentIndex === 1
            onTriggered: qs.refreshWifi(true)
        }
        Timer {
            interval: 6000
            repeat: true
            running: root.expanded && stack.currentIndex === 2
            onTriggered: qs.refreshBluetooth(false)
        }

        StackLayout {
            id: stack
            anchors.fill: parent
            anchors.margins: Kirigami.Units.largeSpacing
            currentIndex: 0

            // ------------------------------------------------------------ page 0 : principale
            ColumnLayout {
                spacing: Kirigami.Units.largeSpacing

                // En-tête : batterie + boutons système
                RowLayout {
                    Layout.fillWidth: true
                    spacing: Kirigami.Units.smallSpacing

                    QsIcon {
                        source: Util.batteryIcon(qs.batteryLevel, qs.batteryCharging, qs.hasBattery)
                        tint: (qs.hasBattery && qs.batteryLevel <= 15 && !qs.batteryCharging)
                              ? Kirigami.Theme.negativeTextColor : Kirigami.Theme.textColor
                        implicitWidth: Kirigami.Units.iconSizes.medium
                        implicitHeight: Kirigami.Units.iconSizes.medium
                    }
                    ColumnLayout {
                        spacing: 0
                        PlasmaComponents.Label {
                            text: qs.hasBattery ? qs.batteryLevel + " %" : "Secteur"
                            font.bold: true
                        }
                        PlasmaComponents.Label {
                            visible: text.length > 0
                            font: Kirigami.Theme.smallFont
                            opacity: 0.7
                            text: !qs.hasBattery ? "Aucune batterie détectée"
                                  : qs.batteryStatus === "Charging" ? "En charge"
                                  : qs.batteryStatus === "Discharging" ? "Sur batterie"
                                  : qs.batteryStatus === "Full" ? "Chargée"
                                  : qs.batteryStatus === "Not charging" ? "Branchée" : ""
                        }
                    }

                    Item { Layout.fillWidth: true }

                    PlasmaComponents.ToolButton {
                        icon.name: "view-refresh"
                        onClicked: qs.refresh()
                        QQC2.ToolTip.text: "Actualiser"
                        QQC2.ToolTip.visible: hovered
                    }
                    PlasmaComponents.ToolButton {
                        icon.name: "configure"
                        onClicked: qs.openSettings("")
                        QQC2.ToolTip.text: "Paramètres système"
                        QQC2.ToolTip.visible: hovered
                    }
                    PlasmaComponents.ToolButton {
                        icon.name: "system-lock-screen"
                        onClicked: qs.lockScreen()
                        QQC2.ToolTip.text: "Verrouiller l'écran"
                        QQC2.ToolTip.visible: hovered
                    }
                    PlasmaComponents.ToolButton {
                        icon.name: "system-shutdown"
                        onClicked: qs.promptShutdown()
                        QQC2.ToolTip.text: "Éteindre / redémarrer…"
                        QQC2.ToolTip.visible: hovered
                    }
                }

                // Volume
                RowLayout {
                    Layout.fillWidth: true
                    spacing: Kirigami.Units.smallSpacing

                    PlasmaComponents.ToolButton {
                        flat: true
                        onClicked: qs.toggleMute()
                        contentItem: QsIcon {
                            source: Util.volumeIcon(qs.volume, qs.muted)
                        }
                    }
                    PlasmaComponents.Slider {
                        Layout.fillWidth: true
                        from: 0
                        to: 100
                        stepSize: 1
                        opacity: qs.muted ? 0.5 : 1
                        value: Math.min(100, qs.volume)
                        onMoved: qs.setVolume(value)
                    }
                    PlasmaComponents.Label {
                        Layout.preferredWidth: Kirigami.Units.gridUnit * 2.2
                        horizontalAlignment: Text.AlignRight
                        text: qs.muted ? "Muet" : qs.volume + " %"
                    }
                }

                // Luminosité (uniquement si un rétroéclairage est détecté)
                RowLayout {
                    Layout.fillWidth: true
                    visible: qs.hasBrightness
                    spacing: Kirigami.Units.smallSpacing

                    Item {
                        Layout.preferredWidth: Kirigami.Units.iconSizes.medium + Kirigami.Units.smallSpacing * 2
                        Layout.preferredHeight: Kirigami.Units.iconSizes.medium
                        QsIcon {
                            anchors.centerIn: parent
                            source: "brightness-high"
                        }
                    }
                    PlasmaComponents.Slider {
                        Layout.fillWidth: true
                        from: 1
                        to: 100
                        stepSize: 1
                        value: qs.brightness
                        onMoved: qs.setBrightness(value)
                    }
                    PlasmaComponents.Label {
                        Layout.preferredWidth: Kirigami.Units.gridUnit * 2.2
                        horizontalAlignment: Text.AlignRight
                        text: qs.brightness + " %"
                    }
                }

                // Grille des tuiles
                GridLayout {
                    Layout.fillWidth: true
                    columns: 2
                    rowSpacing: Kirigami.Units.smallSpacing
                    columnSpacing: Kirigami.Units.smallSpacing

                    QuickToggle {
                        Layout.fillWidth: true
                        Layout.preferredWidth: 1
                        iconName: Util.wifiIcon(qs.wifiEnabled, qs.wifiConnected, qs.wifiSignal)
                        title: "Wi-Fi"
                        subtitle: !qs.wifiEnabled ? "Désactivé"
                                  : qs.wifiConnected ? qs.wifiSsid
                                  : qs.ethernetConnected ? "Filaire connecté" : "Non connecté"
                        active: qs.wifiEnabled
                        hasDetails: true
                        onToggled: qs.toggleWifi()
                        onDetailsRequested: {
                            if (!qs.wifiEnabled) qs.setWifiEnabled(true);
                            qs.wifiModel.clear();
                            stack.currentIndex = 1;
                            qs.refreshWifi(false);
                            qs.refreshWifi(true);
                        }
                    }
                    QuickToggle {
                        Layout.fillWidth: true
                        Layout.preferredWidth: 1
                        iconName: qs.btPowered ? "network-bluetooth-activated" : "network-bluetooth"
                        title: "Bluetooth"
                        subtitle: !qs.btPresent ? "Indisponible"
                                  : !qs.btPowered ? "Désactivé"
                                  : qs.btConnectedCount > 0 ? qs.btConnectedCount + " connecté(s)" : "Activé"
                        active: qs.btPowered
                        hasDetails: true
                        onToggled: if (qs.btPresent) qs.toggleBluetooth()
                        onDetailsRequested: {
                            qs.btModel.clear();
                            stack.currentIndex = 2;
                            qs.refreshBluetooth(false);
                        }
                    }
                    QuickToggle {
                        Layout.fillWidth: true
                        Layout.preferredWidth: 1
                        iconName: Util.profileIcon(qs.powerProfile)
                        title: "Mode d'énergie"
                        subtitle: Util.profileLabel(qs.powerProfile)
                        active: qs.powerProfile === "performance" || qs.powerProfile === "power-saver"
                        onToggled: qs.cycleProfile()
                    }
                    QuickToggle {
                        Layout.fillWidth: true
                        Layout.preferredWidth: 1
                        iconName: qs.nightOn ? "redshift-status-on" : "redshift-status-off"
                        title: "Mode nuit"
                        subtitle: qs.nightOn ? qs.nightTemperature + " K" : "Désactivé"
                        active: qs.nightOn
                        onToggled: qs.toggleNight()
                    }
                    QuickToggle {
                        Layout.fillWidth: true
                        Layout.preferredWidth: 1
                        iconName: "contrast"
                        title: "Style sombre"
                        subtitle: qs.isDark ? "Sombre" : "Clair"
                        active: qs.isDark
                        onToggled: qs.toggleDark()
                    }
                    QuickToggle {
                        Layout.fillWidth: true
                        Layout.preferredWidth: 1
                        iconName: qs.dndOn ? "notifications-disabled" : "notifications"
                        title: "Ne pas déranger"
                        subtitle: qs.dndOn ? "Activé" : "Désactivé"
                        active: qs.dndOn
                        onToggled: qs.toggleDnd()
                    }
                    QuickToggle {
                        Layout.fillWidth: true
                        Layout.columnSpan: 2
                        iconName: qs.airplane ? "network-flightmode-on" : "network-flightmode-off"
                        title: "Mode avion"
                        subtitle: qs.airplane ? "Wi-Fi et Bluetooth coupés" : ""
                        active: qs.airplane
                        onToggled: qs.toggleAirplane()
                    }
                }

                PlasmaComponents.Label {
                    Layout.fillWidth: true
                    visible: text.length > 0
                    text: qs.statusMessage
                    color: Kirigami.Theme.negativeTextColor
                    wrapMode: Text.Wrap
                    font: Kirigami.Theme.smallFont
                }

                Item { Layout.fillHeight: true }
            }

            // ------------------------------------------------------------ page 1 : Wi-Fi
            WifiPage {
                backend: qs
                onBack: stack.currentIndex = 0
            }

            // ------------------------------------------------------------ page 2 : Bluetooth
            BluetoothPage {
                backend: qs
                onBack: stack.currentIndex = 0
            }
        }
    }
}
