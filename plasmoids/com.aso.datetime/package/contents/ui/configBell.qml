import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM
import org.kde.kquickcontrols as KQuickControls

KCM.SimpleKCM {
    id: page

    property bool cfg_showBell
    property string cfg_bellIcon
    property string cfg_bellIconUnread
    property string cfg_bellIconDnd
    property int cfg_bellSize
    property color cfg_bellColor
    property bool cfg_bellColorCustom
    property bool cfg_bellFirst
    property bool cfg_showBadge
    property int cfg_badgeStyle
    property color cfg_badgeColor
    property bool cfg_badgeColorCustom
    property int cfg_middleClickAction

    Kirigami.FormLayout {
        QQC2.CheckBox {
            text: "Afficher la cloche de notifications"
            checked: page.cfg_showBell
            onToggled: page.cfg_showBell = checked
        }
        IconChooser {
            Kirigami.FormData.label: "Icône normale"
            enabled: page.cfg_showBell
            iconName: page.cfg_bellIcon
            defaultIcon: "notifications"
            onPicked: name => page.cfg_bellIcon = name
        }
        IconChooser {
            Kirigami.FormData.label: "Icône avec notifications non lues"
            enabled: page.cfg_showBell
            iconName: page.cfg_bellIconUnread
            defaultIcon: "notifications"
            onPicked: name => page.cfg_bellIconUnread = name
        }
        IconChooser {
            Kirigami.FormData.label: "Icône « Ne pas déranger »"
            enabled: page.cfg_showBell
            iconName: page.cfg_bellIconDnd
            defaultIcon: "notifications-disabled"
            onPicked: name => page.cfg_bellIconDnd = name
        }
        QQC2.SpinBox {
            Kirigami.FormData.label: "Taille de l'icône (px, 0 = automatique)"
            enabled: page.cfg_showBell
            from: 0
            to: 64
            stepSize: 1
            editable: true
            value: page.cfg_bellSize
            onValueModified: page.cfg_bellSize = value
        }
        RowLayout {
            Kirigami.FormData.label: "Couleur de l'icône"
            enabled: page.cfg_showBell
            QQC2.CheckBox {
                text: "Personnalisée"
                checked: page.cfg_bellColorCustom
                onToggled: page.cfg_bellColorCustom = checked
            }
            KQuickControls.ColorButton {
                enabled: page.cfg_bellColorCustom
                showAlphaChannel: false
                color: page.cfg_bellColor
                onAccepted: c => page.cfg_bellColor = c
            }
        }
        QQC2.CheckBox {
            enabled: page.cfg_showBell
            text: "Cloche à gauche du texte"
            checked: page.cfg_bellFirst
            onToggled: page.cfg_bellFirst = checked
        }
        Kirigami.Separator {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: "Pastille"
        }
        QQC2.CheckBox {
            enabled: page.cfg_showBell
            text: "Signaler les notifications non lues"
            checked: page.cfg_showBadge
            onToggled: page.cfg_showBadge = checked
        }
        QQC2.ComboBox {
            Kirigami.FormData.label: "Style"
            enabled: page.cfg_showBell && page.cfg_showBadge
            model: [{"text": "Point", "value": 0}, {"text": "Nombre", "value": 1}]
            textRole: "text"
            valueRole: "value"
            currentIndex: Math.max(0, indexOfValue(page.cfg_badgeStyle))
            onActivated: page.cfg_badgeStyle = currentValue
        }
        RowLayout {
            Kirigami.FormData.label: "Couleur de la pastille"
            enabled: page.cfg_showBell && page.cfg_showBadge
            QQC2.CheckBox {
                text: "Personnalisée"
                checked: page.cfg_badgeColorCustom
                onToggled: page.cfg_badgeColorCustom = checked
            }
            KQuickControls.ColorButton {
                enabled: page.cfg_badgeColorCustom
                showAlphaChannel: false
                color: page.cfg_badgeColor
                onAccepted: c => page.cfg_badgeColor = c
            }
        }
        Kirigami.Separator {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: "Clic du milieu"
        }
        QQC2.ComboBox {
            Kirigami.FormData.label: "Action"
            model: [{"text": "Activer / couper « Ne pas déranger »", "value": 0}, {"text": "Effacer les notifications", "value": 1}, {"text": "Aucune", "value": 2}]
            textRole: "text"
            valueRole: "value"
            currentIndex: Math.max(0, indexOfValue(page.cfg_middleClickAction))
            onActivated: page.cfg_middleClickAction = currentValue
        }
    }
}
