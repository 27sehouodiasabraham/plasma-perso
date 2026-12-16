import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    id: page

    property bool cfg_tileWifi
    property bool cfg_tileBluetooth
    property bool cfg_tileProfile
    property bool cfg_tileNight
    property bool cfg_tileDark
    property bool cfg_tileDnd
    property bool cfg_tileAirplane
    property int cfg_tileColumns
    property string cfg_tileOrder
    property bool cfg_showBatteryHeader
    property bool cfg_showVolume
    property bool cfg_showBrightness
    property bool cfg_btnRefresh
    property bool cfg_btnSettings
    property bool cfg_btnLock
    property bool cfg_btnShutdown

    Kirigami.FormLayout {
        Kirigami.Separator {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: "Tuiles d'action rapide"
        }
        QQC2.CheckBox {
            text: "Wi-Fi"
            checked: page.cfg_tileWifi
            onToggled: page.cfg_tileWifi = checked
        }
        QQC2.CheckBox {
            text: "Bluetooth"
            checked: page.cfg_tileBluetooth
            onToggled: page.cfg_tileBluetooth = checked
        }
        QQC2.CheckBox {
            text: "Mode d'énergie"
            checked: page.cfg_tileProfile
            onToggled: page.cfg_tileProfile = checked
        }
        QQC2.CheckBox {
            text: "Mode nuit"
            checked: page.cfg_tileNight
            onToggled: page.cfg_tileNight = checked
        }
        QQC2.CheckBox {
            text: "Style sombre / clair"
            checked: page.cfg_tileDark
            onToggled: page.cfg_tileDark = checked
        }
        QQC2.CheckBox {
            text: "Ne pas déranger"
            checked: page.cfg_tileDnd
            onToggled: page.cfg_tileDnd = checked
        }
        QQC2.CheckBox {
            text: "Mode avion"
            checked: page.cfg_tileAirplane
            onToggled: page.cfg_tileAirplane = checked
        }
        QQC2.ComboBox {
            Kirigami.FormData.label: "Colonnes"
            model: [{"text": "1 colonne", "value": 1}, {"text": "2 colonnes", "value": 2}, {"text": "3 colonnes", "value": 3}, {"text": "4 colonnes", "value": 4}]
            textRole: "text"
            valueRole: "value"
            currentIndex: Math.max(0, indexOfValue(page.cfg_tileColumns))
            onActivated: page.cfg_tileColumns = currentValue
        }
        QQC2.TextField {
            Kirigami.FormData.label: "Ordre des tuiles"
            Layout.preferredWidth: Kirigami.Units.gridUnit * 16
            placeholderText: ""
            text: page.cfg_tileOrder
            onTextEdited: page.cfg_tileOrder = text
        }
        QQC2.Label {
            Layout.maximumWidth: Kirigami.Units.gridUnit * 24
            wrapMode: Text.Wrap
            opacity: 0.7
            font: Kirigami.Theme.smallFont
            text: "Identifiants : wifi, bluetooth, profile, night, dark, dnd, airplane. Réordonne-les en les séparant par des virgules ; une tuile décochée ci-dessus n'est jamais affichée."
        }
        Kirigami.Separator {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: "Éléments de la fenêtre"
        }
        QQC2.CheckBox {
            text: "Batterie (en-tête)"
            checked: page.cfg_showBatteryHeader
            onToggled: page.cfg_showBatteryHeader = checked
        }
        QQC2.CheckBox {
            text: "Curseur de volume"
            checked: page.cfg_showVolume
            onToggled: page.cfg_showVolume = checked
        }
        QQC2.CheckBox {
            text: "Curseur de luminosité (si détecté)"
            checked: page.cfg_showBrightness
            onToggled: page.cfg_showBrightness = checked
        }
        QQC2.CheckBox {
            text: "Bouton Actualiser"
            checked: page.cfg_btnRefresh
            onToggled: page.cfg_btnRefresh = checked
        }
        QQC2.CheckBox {
            text: "Bouton Paramètres système"
            checked: page.cfg_btnSettings
            onToggled: page.cfg_btnSettings = checked
        }
        QQC2.CheckBox {
            text: "Bouton Verrouiller"
            checked: page.cfg_btnLock
            onToggled: page.cfg_btnLock = checked
        }
        QQC2.CheckBox {
            text: "Bouton Éteindre"
            checked: page.cfg_btnShutdown
            onToggled: page.cfg_btnShutdown = checked
        }
    }
}
