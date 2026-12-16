import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    id: page

    property int cfg_refreshOpenSec
    property int cfg_refreshClosedSec
    property int cfg_wifiRescanSec
    property int cfg_btScanSec
    property string cfg_darkScheme
    property string cfg_lightScheme
    property int cfg_nightTemperature
    property int cfg_lowBatteryThreshold
    property bool cfg_volumeBoost

    Kirigami.FormLayout {
        Kirigami.Separator {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: "Actualisation"
        }
        QQC2.SpinBox {
            Kirigami.FormData.label: "Fenêtre ouverte (secondes)"
            from: 1
            to: 60
            stepSize: 1
            editable: true
            value: page.cfg_refreshOpenSec
            onValueModified: page.cfg_refreshOpenSec = value
        }
        QQC2.SpinBox {
            Kirigami.FormData.label: "Fenêtre fermée (secondes)"
            from: 5
            to: 300
            stepSize: 1
            editable: true
            value: page.cfg_refreshClosedSec
            onValueModified: page.cfg_refreshClosedSec = value
        }
        QQC2.SpinBox {
            Kirigami.FormData.label: "Nouvelle recherche Wi-Fi (secondes)"
            from: 5
            to: 120
            stepSize: 1
            editable: true
            value: page.cfg_wifiRescanSec
            onValueModified: page.cfg_wifiRescanSec = value
        }
        QQC2.SpinBox {
            Kirigami.FormData.label: "Durée de la recherche Bluetooth (secondes)"
            from: 3
            to: 30
            stepSize: 1
            editable: true
            value: page.cfg_btScanSec
            onValueModified: page.cfg_btScanSec = value
        }
        Kirigami.Separator {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: "Style sombre / clair"
        }
        QQC2.TextField {
            Kirigami.FormData.label: "Schéma sombre"
            Layout.preferredWidth: Kirigami.Units.gridUnit * 16
            placeholderText: ""
            text: page.cfg_darkScheme
            onTextEdited: page.cfg_darkScheme = text
        }
        QQC2.TextField {
            Kirigami.FormData.label: "Schéma clair"
            Layout.preferredWidth: Kirigami.Units.gridUnit * 16
            placeholderText: ""
            text: page.cfg_lightScheme
            onTextEdited: page.cfg_lightScheme = text
        }
        QQC2.Label {
            Layout.maximumWidth: Kirigami.Units.gridUnit * 24
            wrapMode: Text.Wrap
            opacity: 0.7
            font: Kirigami.Theme.smallFont
            text: "Noms exacts des schémas de couleurs. Liste : plasma-apply-colorscheme --list-schemes"
        }
        Kirigami.Separator {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: "Mode nuit"
        }
        QQC2.SpinBox {
            Kirigami.FormData.label: "Température (K)"
            from: 1000
            to: 6500
            stepSize: 100
            editable: true
            value: page.cfg_nightTemperature
            onValueModified: page.cfg_nightTemperature = value
        }
        Kirigami.Separator {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: "Divers"
        }
        QQC2.SpinBox {
            Kirigami.FormData.label: "Batterie faible : rouge sous (%)"
            from: 0
            to: 50
            stepSize: 1
            editable: true
            value: page.cfg_lowBatteryThreshold
            onValueModified: page.cfg_lowBatteryThreshold = value
        }
        QQC2.CheckBox {
            text: "Autoriser un volume supérieur à 100 %"
            checked: page.cfg_volumeBoost
            onToggled: page.cfg_volumeBoost = checked
        }
    }
}
