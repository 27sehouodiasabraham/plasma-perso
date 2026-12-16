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

    readonly property var cfg: Plasmoid.configuration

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
    // Tuiles : liste visible (cases cochées + ordre choisi) et description de chaque tuile
    // =====================================================================
    readonly property var tileFlags: ({
        wifi: cfg.tileWifi, bluetooth: cfg.tileBluetooth, profile: cfg.tileProfile, night: cfg.tileNight,
        dark: cfg.tileDark, dnd: cfg.tileDnd, airplane: cfg.tileAirplane
    })

    readonly property var tileIds: {
        var flags = tileFlags, out = [], seen = {};
        (cfg.tileOrder || "").split(",").forEach(function (s) {
            s = s.trim();
            if (flags[s] && !seen[s]) { out.push(s); seen[s] = true; }
        });
        ["wifi", "bluetooth", "profile", "night", "dark", "dnd", "airplane"].forEach(function (s) {
            if (flags[s] && !seen[s]) out.push(s);
        });
        return out;
    }

    function tileIcon(id) {
        switch (id) {
        case "wifi": return cfg.tileWifiIcon || Util.wifiIcon(qs.wifiEnabled, qs.wifiConnected, qs.wifiSignal);
        case "bluetooth": return cfg.tileBluetoothIcon || (qs.btPowered ? "network-bluetooth-activated" : "network-bluetooth");
        case "profile": return cfg.tileProfileIcon || Util.profileIcon(qs.powerProfile);
        case "night": return cfg.tileNightIcon || (qs.nightOn ? "redshift-status-on" : "redshift-status-off");
        case "dark": return cfg.tileDarkIcon || "contrast";
        case "dnd": return cfg.tileDndIcon || (qs.dndOn ? "notifications-disabled" : "notifications");
        case "airplane": return cfg.tileAirplaneIcon || (qs.airplane ? "network-flightmode-on" : "network-flightmode-off");
        }
        return "";
    }

    function tileTitle(id) {
        switch (id) {
        case "wifi": return "Wi-Fi";
        case "bluetooth": return "Bluetooth";
        case "profile": return "Mode d'énergie";
        case "night": return "Mode nuit";
        case "dark": return "Style sombre";
        case "dnd": return "Ne pas déranger";
        case "airplane": return "Mode avion";
        }
        return id;
    }

    function tileSubtitle(id) {
        switch (id) {
        case "wifi": return !qs.wifiEnabled ? "Désactivé" : qs.wifiConnected ? qs.wifiSsid : qs.ethernetConnected ? "Filaire connecté" : "Non connecté";
        case "bluetooth": return !qs.btPresent ? "Indisponible" : !qs.btPowered ? "Désactivé" : qs.btConnectedCount > 0 ? qs.btConnectedCount + " connecté(s)" : "Activé";
        case "profile": return Util.profileLabel(qs.powerProfile);
        case "night": return qs.nightOn ? qs.nightTemperature + " K" : "Désactivé";
        case "dark": return qs.isDark ? "Sombre" : "Clair";
        case "dnd": return qs.dndOn ? "Activé" : "Désactivé";
        case "airplane": return qs.airplane ? "Wi-Fi et Bluetooth coupés" : "";
        }
        return "";
    }

    function tileActive(id) {
        switch (id) {
        case "wifi": return qs.wifiEnabled;
        case "bluetooth": return qs.btPowered;
        case "profile": return qs.powerProfile === "performance" || qs.powerProfile === "power-saver";
        case "night": return qs.nightOn;
        case "dark": return qs.isDark;
        case "dnd": return qs.dndOn;
        case "airplane": return qs.airplane;
        }
        return false;
    }

    function tileToggle(id) {
        switch (id) {
        case "wifi": qs.toggleWifi(); break;
        case "bluetooth": if (qs.btPresent) qs.toggleBluetooth(); break;
        case "profile": qs.cycleProfile(); break;
        case "night": qs.toggleNight(); break;
        case "dark": qs.toggleDark(); break;
        case "dnd": qs.toggleDnd(); break;
        case "airplane": qs.toggleAirplane(); break;
        }
    }

    // =====================================================================
    // Représentation compacte (dans le panneau)
    // =====================================================================
    compactRepresentation: MouseArea {
        id: compact

        readonly property bool vertical: Plasmoid.formFactor === PlasmaCore.Types.Vertical
        readonly property int iconPx: root.cfg.barIconSize > 0 ? root.cfg.barIconSize : Kirigami.Units.iconSizes.smallMedium
        readonly property color barTint: root.cfg.barIconColorCustom ? root.cfg.barIconColor : Kirigami.Theme.textColor
        readonly property bool lowBattery: qs.hasBattery && qs.batteryLevel <= root.cfg.lowBatteryThreshold && !qs.batteryCharging
        readonly property bool anyShown: root.cfg.barShowWifi || root.cfg.barShowBattery || root.cfg.barShowVolume
                                         || (root.cfg.barShowBluetooth && qs.btPowered)

        acceptedButtons: Qt.LeftButton | Qt.MiddleButton
        hoverEnabled: true
        opacity: root.cfg.barOpacity / 100

        Layout.minimumWidth: grid.implicitWidth + Kirigami.Units.smallSpacing * 2
        Layout.minimumHeight: grid.implicitHeight + Kirigami.Units.smallSpacing
        Layout.preferredWidth: Layout.minimumWidth
        Layout.preferredHeight: Layout.minimumHeight

        onClicked: mouse => {
            if (mouse.button === Qt.MiddleButton) {
                if (root.cfg.middleClick === 0) qs.toggleMute();
            } else {
                root.expanded = !root.expanded;
            }
        }
        onWheel: wheel => {
            if (root.cfg.wheelVolume) {
                qs.setVolume(qs.volume + (wheel.angleDelta.y > 0 ? root.cfg.wheelStep : -root.cfg.wheelStep));
                wheel.accepted = true;
            } else {
                wheel.accepted = false;
            }
        }

        GridLayout {
            id: grid
            anchors.centerIn: parent
            flow: compact.vertical ? GridLayout.TopToBottom : GridLayout.LeftToRight
            rowSpacing: root.cfg.barSpacing
            columnSpacing: root.cfg.barSpacing

            QsIcon {
                visible: root.cfg.barShowWifi
                source: root.cfg.barWifiIcon || (qs.ethernetConnected && !qs.wifiConnected
                        ? "network-wired-activated"
                        : Util.wifiIcon(qs.wifiEnabled, qs.wifiConnected, qs.wifiSignal))
                tint: compact.barTint
                Layout.preferredWidth: compact.iconPx
                Layout.preferredHeight: compact.iconPx
            }
            QsIcon {
                visible: root.cfg.barShowBluetooth && qs.btPowered
                source: root.cfg.barBluetoothIcon || "network-bluetooth-activated"
                tint: compact.barTint
                Layout.preferredWidth: compact.iconPx
                Layout.preferredHeight: compact.iconPx
            }
            QsIcon {
                visible: root.cfg.barShowVolume
                source: root.cfg.barVolumeIcon || Util.volumeIcon(qs.volume, qs.muted)
                tint: compact.barTint
                Layout.preferredWidth: compact.iconPx
                Layout.preferredHeight: compact.iconPx
            }
            RowLayout {
                visible: root.cfg.barShowBattery
                spacing: 2
                QsIcon {
                    source: root.cfg.barBatteryIcon || Util.batteryIcon(qs.batteryLevel, qs.batteryCharging, qs.hasBattery)
                    tint: compact.lowBattery ? Kirigami.Theme.negativeTextColor : compact.barTint
                    Layout.preferredWidth: compact.iconPx
                    Layout.preferredHeight: compact.iconPx
                }
                QsLabel {
                    visible: root.cfg.barShowBatteryPercent && qs.hasBattery && !compact.vertical
                    text: qs.batteryLevel + "%"
                    small: true
                    color: compact.barTint
                }
            }
            QsIcon {
                visible: !compact.anyShown
                source: "preferences-system-power-management"
                tint: compact.barTint
                Layout.preferredWidth: compact.iconPx
                Layout.preferredHeight: compact.iconPx
            }
        }
    }

    // =====================================================================
    // Représentation complète (popup)
    // =====================================================================
    fullRepresentation: Item {
        id: full

        Layout.minimumWidth: Kirigami.Units.gridUnit * Math.min(root.cfg.popupWidth, 18)
        Layout.preferredWidth: Kirigami.Units.gridUnit * root.cfg.popupWidth
        Layout.minimumHeight: Kirigami.Units.gridUnit * Math.min(root.cfg.popupHeight, 16)
        Layout.preferredHeight: Kirigami.Units.gridUnit * root.cfg.popupHeight

        // Retour à la page principale quand le popup se ferme.
        Connections {
            target: root
            function onExpandedChanged() {
                if (!root.expanded) stack.currentIndex = 0;
            }
        }

        // Rafraîchissement périodique de la page ouverte.
        Timer {
            interval: root.cfg.wifiRescanSec * 1000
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
            opacity: root.cfg.contentOpacity / 100

            // ------------------------------------------------------------ page 0 : principale
            ColumnLayout {
                spacing: Kirigami.Units.largeSpacing

                // En-tête : batterie + boutons système
                RowLayout {
                    Layout.fillWidth: true
                    spacing: Kirigami.Units.smallSpacing

                    QsIcon {
                        visible: root.cfg.showBatteryHeader
                        source: root.cfg.batteryHeaderIcon || Util.batteryIcon(qs.batteryLevel, qs.batteryCharging, qs.hasBattery)
                        tint: (qs.hasBattery && qs.batteryLevel <= root.cfg.lowBatteryThreshold && !qs.batteryCharging)
                              ? Kirigami.Theme.negativeTextColor
                              : (root.cfg.iconColorCustom ? root.cfg.iconColor : Kirigami.Theme.textColor)
                        implicitWidth: Kirigami.Units.iconSizes.medium
                        implicitHeight: Kirigami.Units.iconSizes.medium
                    }
                    ColumnLayout {
                        visible: root.cfg.showBatteryHeader
                        spacing: 0
                        QsLabel {
                            text: qs.hasBattery ? qs.batteryLevel + " %" : "Secteur"
                            font.bold: true
                        }
                        QsLabel {
                            visible: text.length > 0
                            small: true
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
                        visible: root.cfg.btnRefresh
                        icon.name: root.cfg.btnRefreshIcon || "view-refresh"
                        onClicked: qs.refresh()
                        QQC2.ToolTip.text: "Actualiser"
                        QQC2.ToolTip.visible: hovered
                    }
                    PlasmaComponents.ToolButton {
                        visible: root.cfg.btnSettings
                        icon.name: root.cfg.btnSettingsIcon || "configure"
                        onClicked: qs.openSettings("")
                        QQC2.ToolTip.text: "Paramètres système"
                        QQC2.ToolTip.visible: hovered
                    }
                    PlasmaComponents.ToolButton {
                        visible: root.cfg.btnLock
                        icon.name: root.cfg.btnLockIcon || "system-lock-screen"
                        onClicked: qs.lockScreen()
                        QQC2.ToolTip.text: "Verrouiller l'écran"
                        QQC2.ToolTip.visible: hovered
                    }
                    PlasmaComponents.ToolButton {
                        visible: root.cfg.btnShutdown
                        icon.name: root.cfg.btnShutdownIcon || "system-shutdown"
                        onClicked: qs.promptShutdown()
                        QQC2.ToolTip.text: "Éteindre / redémarrer…"
                        QQC2.ToolTip.visible: hovered
                    }
                }

                // Volume
                RowLayout {
                    Layout.fillWidth: true
                    visible: root.cfg.showVolume
                    spacing: Kirigami.Units.smallSpacing

                    PlasmaComponents.ToolButton {
                        flat: true
                        onClicked: qs.toggleMute()
                        contentItem: QsIcon {
                            source: root.cfg.volumeIcon || Util.volumeIcon(qs.volume, qs.muted)
                        }
                    }
                    PlasmaComponents.Slider {
                        Layout.fillWidth: true
                        from: 0
                        to: qs.volumeMax
                        stepSize: 1
                        opacity: qs.muted ? 0.5 : 1
                        value: Math.min(qs.volumeMax, qs.volume)
                        onMoved: qs.setVolume(value)
                    }
                    QsLabel {
                        Layout.preferredWidth: Kirigami.Units.gridUnit * 2.4
                        horizontalAlignment: Text.AlignRight
                        text: qs.muted ? "Muet" : qs.volume + " %"
                    }
                }

                // Luminosité (uniquement si un rétroéclairage est détecté)
                RowLayout {
                    Layout.fillWidth: true
                    visible: root.cfg.showBrightness && qs.hasBrightness
                    spacing: Kirigami.Units.smallSpacing

                    Item {
                        Layout.preferredWidth: Kirigami.Units.iconSizes.medium + Kirigami.Units.smallSpacing * 2
                        Layout.preferredHeight: Kirigami.Units.iconSizes.medium
                        QsIcon {
                            anchors.centerIn: parent
                            source: root.cfg.brightnessIcon || "brightness-high"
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
                    QsLabel {
                        Layout.preferredWidth: Kirigami.Units.gridUnit * 2.4
                        horizontalAlignment: Text.AlignRight
                        text: qs.brightness + " %"
                    }
                }

                // Grille des tuiles
                GridLayout {
                    Layout.fillWidth: true
                    columns: root.cfg.tileColumns
                    rowSpacing: Kirigami.Units.smallSpacing
                    columnSpacing: Kirigami.Units.smallSpacing

                    Repeater {
                        model: root.tileIds

                        QuickToggle {
                            required property int index
                            required property string modelData

                            readonly property int count: root.tileIds.length
                            readonly property int cols: Math.max(1, root.cfg.tileColumns)

                            Layout.fillWidth: true
                            Layout.preferredWidth: 1
                            // La dernière tuile occupe la place restante de sa ligne.
                            Layout.columnSpan: index === count - 1 ? cols - (count - 1) % cols : 1

                            iconName: root.tileIcon(modelData)
                            title: root.tileTitle(modelData)
                            subtitle: root.tileSubtitle(modelData)
                            active: root.tileActive(modelData)
                            hasDetails: modelData === "wifi" || modelData === "bluetooth"
                            onToggled: root.tileToggle(modelData)
                            onDetailsRequested: {
                                if (modelData === "wifi") {
                                    if (!qs.wifiEnabled) qs.setWifiEnabled(true);
                                    qs.wifiModel.clear();
                                    stack.currentIndex = 1;
                                    qs.refreshWifi(false);
                                    qs.refreshWifi(true);
                                } else if (modelData === "bluetooth") {
                                    qs.btModel.clear();
                                    stack.currentIndex = 2;
                                    qs.refreshBluetooth(false);
                                }
                            }
                        }
                    }
                }

                QsLabel {
                    Layout.fillWidth: true
                    visible: text.length > 0
                    text: qs.statusMessage
                    color: Kirigami.Theme.negativeTextColor
                    wrapMode: Text.Wrap
                    small: true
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
