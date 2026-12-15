import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCoregit init
git add .
git commit -m "Initial commit: structure du projet plasma-perso"

PlasmoidItem {
    id: root

    // === Représentation compacte (dans le panneau) ===
    compactRepresentation: Item {
        id: compactRoot
        Layout.preferredWidth: Kirigami.Units.iconSizes.medium * 2.2
        Layout.preferredHeight: Kirigami.Units.iconSizes.medium

        RowLayout {
            anchors.fill: parent
            anchors.margins: 2
            spacing: 4

            // Icône batterie
            Kirigami.Icon {
                id: batteryIcon
                source: "battery-100"
                Layout.preferredWidth: Kirigami.Units.iconSizes.smallMedium
                Layout.preferredHeight: Kirigami.Units.iconSizes.smallMedium
            }

            // Icône volume
            Kirigami.Icon {
                id: volumeIcon
                source: "audio-volume-high"
                Layout.preferredWidth: Kirigami.Units.iconSizes.smallMedium
                Layout.preferredHeight: Kirigami.Units.iconSizes.smallMedium
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.expanded = !root.expanded
        }
    }

    // === Représentation complète (popup) ===
    fullRepresentation: Item {
        id: fullRoot
        Layout.preferredWidth: 320
        Layout.preferredHeight: 420

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: Kirigami.Units.largeSpacing
            spacing: Kirigami.Units.smallSpacing

            // En-tête (batterie + volume + luminosité)
            RowLayout {
                Layout.fillWidth: true
                spacing: Kirigami.Units.smallSpacing

                Kirigami.Icon {
                    source: "battery-100"
                    Layout.preferredWidth: Kirigami.Units.iconSizes.medium
                    Layout.preferredHeight: Kirigami.Units.iconSizes.medium
                }

                PlasmaComponents.Label {
                    text: "100 %"
                    font.bold: true
                }

                Item { Layout.fillWidth: true }

                // Boutons en-tête (rafraîchir, paramètres, verrouiller, éteindre)
                PlasmaComponents.ToolButton {
                    icon.name: "view-refresh"
                    flat: true
                }
                PlasmaComponents.ToolButton {
                    icon.name: "configure"
                    flat: true
                }
                PlasmaComponents.ToolButton {
                    icon.name: "system-lock-screen"
                    flat: true
                }
                PlasmaComponents.ToolButton {
                    icon.name: "system-shutdown"
                    flat: true
                }
            }

            // Slider Volume
            RowLayout {
                Layout.fillWidth: true
                Kirigami.Icon {
                    source: "audio-volume-high"
                    Layout.preferredWidth: Kirigami.Units.iconSizes.smallMedium
                }
                PlasmaComponents.Slider {
                    Layout.fillWidth: true
                    from: 0
                    to: 100
                    value: 70
                }
            }

            // Slider Luminosité
            RowLayout {
                Layout.fillWidth: true
                Kirigami.Icon {
                    source: "brightness-high"
                    Layout.preferredWidth: Kirigami.Units.iconSizes.smallMedium
                }
                PlasmaComponents.Slider {
                    Layout.fillWidth: true
                    from: 0
                    to: 100
                    value: 80
                }
            }

            // Grille des boutons rapides
            GridLayout {
                Layout.fillWidth: true
                columns: 2
                rowSpacing: Kirigami.Units.smallSpacing
                columnSpacing: Kirigami.Units.smallSpacing

                // Wi-Fi
                PlasmaComponents.Button {
                    Layout.fillWidth: true
                    text: "Wi-Fi"
                    icon.name: "network-wireless"
                }

                // Bluetooth
                PlasmaComponents.Button {
                    Layout.fillWidth: true
                    text: "Bluetooth"
                    icon.name: "network-bluetooth"
                    highlighted: true
                }

                // Mode d'énergie
                PlasmaComponents.Button {
                    Layout.fillWidth: true
                    text: "Mode puissance\nÉquilibré"
                    icon.name: "battery-profile-balanced"
                }

                // Mode nuit
                PlasmaComponents.Button {
                    Layout.fillWidth: true
                    text: "Mode nuit"
                    icon.name: "redshift-status-on"
                }

                // Style sombre
                PlasmaComponents.Button {
                    Layout.fillWidth: true
                    text: "Style sombre"
                    icon.name: "preferences-desktop-theme"
                    highlighted: true
                }

                // Ne pas déranger
                PlasmaComponents.Button {
                    Layout.fillWidth: true
                    text: "Ne pas déranger"
                    icon.name: "notifications-disabled"
                }

                // Mode avion
                PlasmaComponents.Button {
                    Layout.fillWidth: true
                    Layout.columnSpan: 2
                    text: "Mode avion"
                    icon.name: "network-flightmode-on"
                }
            }

            Item { Layout.fillHeight: true }
        }
    }

    // Taille préférée du popup
    preferredRepresentation: compactRepresentation
}
