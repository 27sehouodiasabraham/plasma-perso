import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    id: page

    property string cfg_tileWifiIcon
    property string cfg_tileBluetoothIcon
    property string cfg_tileProfileIcon
    property string cfg_tileNightIcon
    property string cfg_tileDarkIcon
    property string cfg_tileDndIcon
    property string cfg_tileAirplaneIcon
    property string cfg_volumeIcon
    property string cfg_brightnessIcon
    property string cfg_batteryHeaderIcon
    property string cfg_btnRefreshIcon
    property string cfg_btnSettingsIcon
    property string cfg_btnLockIcon
    property string cfg_btnShutdownIcon

    Kirigami.FormLayout {
        QQC2.Label {
            Layout.maximumWidth: Kirigami.Units.gridUnit * 24
            wrapMode: Text.Wrap
            opacity: 0.7
            font: Kirigami.Theme.smallFont
            text: "Laisse « Par défaut » pour garder l'icône automatique (qui change selon l'état)."
        }
        Kirigami.Separator {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: "Tuiles"
        }
        IconChooser {
            Kirigami.FormData.label: "Wi-Fi"
            iconName: page.cfg_tileWifiIcon
            defaultIcon: "network-wireless-signal-excellent"
            onPicked: name => page.cfg_tileWifiIcon = name
        }
        IconChooser {
            Kirigami.FormData.label: "Bluetooth"
            iconName: page.cfg_tileBluetoothIcon
            defaultIcon: "network-bluetooth-activated"
            onPicked: name => page.cfg_tileBluetoothIcon = name
        }
        IconChooser {
            Kirigami.FormData.label: "Mode d'énergie"
            iconName: page.cfg_tileProfileIcon
            defaultIcon: "battery-profile-balanced"
            onPicked: name => page.cfg_tileProfileIcon = name
        }
        IconChooser {
            Kirigami.FormData.label: "Mode nuit"
            iconName: page.cfg_tileNightIcon
            defaultIcon: "redshift-status-on"
            onPicked: name => page.cfg_tileNightIcon = name
        }
        IconChooser {
            Kirigami.FormData.label: "Style sombre / clair"
            iconName: page.cfg_tileDarkIcon
            defaultIcon: "contrast"
            onPicked: name => page.cfg_tileDarkIcon = name
        }
        IconChooser {
            Kirigami.FormData.label: "Ne pas déranger"
            iconName: page.cfg_tileDndIcon
            defaultIcon: "notifications"
            onPicked: name => page.cfg_tileDndIcon = name
        }
        IconChooser {
            Kirigami.FormData.label: "Mode avion"
            iconName: page.cfg_tileAirplaneIcon
            defaultIcon: "network-flightmode-on"
            onPicked: name => page.cfg_tileAirplaneIcon = name
        }
        Kirigami.Separator {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: "Curseurs et en-tête"
        }
        IconChooser {
            Kirigami.FormData.label: "Volume"
            iconName: page.cfg_volumeIcon
            defaultIcon: "audio-volume-high"
            onPicked: name => page.cfg_volumeIcon = name
        }
        IconChooser {
            Kirigami.FormData.label: "Luminosité"
            iconName: page.cfg_brightnessIcon
            defaultIcon: "brightness-high"
            onPicked: name => page.cfg_brightnessIcon = name
        }
        IconChooser {
            Kirigami.FormData.label: "Batterie"
            iconName: page.cfg_batteryHeaderIcon
            defaultIcon: "battery-100"
            onPicked: name => page.cfg_batteryHeaderIcon = name
        }
        IconChooser {
            Kirigami.FormData.label: "Bouton Actualiser"
            iconName: page.cfg_btnRefreshIcon
            defaultIcon: "view-refresh"
            onPicked: name => page.cfg_btnRefreshIcon = name
        }
        IconChooser {
            Kirigami.FormData.label: "Bouton Paramètres"
            iconName: page.cfg_btnSettingsIcon
            defaultIcon: "configure"
            onPicked: name => page.cfg_btnSettingsIcon = name
        }
        IconChooser {
            Kirigami.FormData.label: "Bouton Verrouiller"
            iconName: page.cfg_btnLockIcon
            defaultIcon: "system-lock-screen"
            onPicked: name => page.cfg_btnLockIcon = name
        }
        IconChooser {
            Kirigami.FormData.label: "Bouton Éteindre"
            iconName: page.cfg_btnShutdownIcon
            defaultIcon: "system-shutdown"
            onPicked: name => page.cfg_btnShutdownIcon = name
        }
    }
}
