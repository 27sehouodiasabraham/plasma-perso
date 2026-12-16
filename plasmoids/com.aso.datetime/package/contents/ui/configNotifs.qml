import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    id: page

    property bool cfg_showDndButton
    property bool cfg_showClearButton
    property bool cfg_showDismissButton
    property bool cfg_showAppIcons
    property bool cfg_showAppName
    property bool cfg_showNotifTime
    property bool cfg_markReadOnOpen
    property int cfg_maxBodyLines
    property int cfg_maxNotifications
    property int cfg_cardRadius
    property int cfg_cardOpacity

    Kirigami.FormLayout {
        QQC2.CheckBox {
            text: "Bouton « Ne pas déranger »"
            checked: page.cfg_showDndButton
            onToggled: page.cfg_showDndButton = checked
        }
        QQC2.CheckBox {
            text: "Bouton « Effacer »"
            checked: page.cfg_showClearButton
            onToggled: page.cfg_showClearButton = checked
        }
        QQC2.CheckBox {
            text: "Bouton fermer sur chaque notification"
            checked: page.cfg_showDismissButton
            onToggled: page.cfg_showDismissButton = checked
        }
        QQC2.CheckBox {
            text: "Icône de l'application"
            checked: page.cfg_showAppIcons
            onToggled: page.cfg_showAppIcons = checked
        }
        QQC2.CheckBox {
            text: "Nom de l'application"
            checked: page.cfg_showAppName
            onToggled: page.cfg_showAppName = checked
        }
        QQC2.CheckBox {
            text: "Heure (« il y a 5 min »)"
            checked: page.cfg_showNotifTime
            onToggled: page.cfg_showNotifTime = checked
        }
        QQC2.CheckBox {
            text: "Marquer comme lues à l'ouverture"
            checked: page.cfg_markReadOnOpen
            onToggled: page.cfg_markReadOnOpen = checked
        }
        QQC2.SpinBox {
            Kirigami.FormData.label: "Lignes de texte par notification"
            from: 1
            to: 12
            stepSize: 1
            editable: true
            value: page.cfg_maxBodyLines
            onValueModified: page.cfg_maxBodyLines = value
        }
        QQC2.SpinBox {
            Kirigami.FormData.label: "Nombre maximum affiché (0 = illimité)"
            from: 0
            to: 200
            stepSize: 1
            editable: true
            value: page.cfg_maxNotifications
            onValueModified: page.cfg_maxNotifications = value
        }
        QQC2.SpinBox {
            Kirigami.FormData.label: "Arrondi des cartes (px)"
            from: 0
            to: 30
            stepSize: 1
            editable: true
            value: page.cfg_cardRadius
            onValueModified: page.cfg_cardRadius = value
        }
        RowLayout {
            Kirigami.FormData.label: "Opacité du fond des cartes"
            QQC2.Slider {
                Layout.preferredWidth: Kirigami.Units.gridUnit * 12
                from: 0
                to: 100
                stepSize: 1
                value: page.cfg_cardOpacity
                onMoved: page.cfg_cardOpacity = Math.round(value)
            }
            QQC2.Label {
                Layout.preferredWidth: Kirigami.Units.gridUnit * 3
                text: page.cfg_cardOpacity + " %"
            }
        }
    }
}
