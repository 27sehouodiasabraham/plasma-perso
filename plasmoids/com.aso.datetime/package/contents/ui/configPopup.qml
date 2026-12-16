import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    id: page

    property bool cfg_showNotificationsPane
    property bool cfg_showCalendarPane
    property int cfg_paneOrder
    property int cfg_popupWidth
    property int cfg_popupHeight
    property int cfg_contentOpacity

    Kirigami.FormLayout {
        QQC2.CheckBox {
            text: "Afficher les notifications"
            checked: page.cfg_showNotificationsPane
            onToggled: page.cfg_showNotificationsPane = checked
        }
        QQC2.CheckBox {
            text: "Afficher le calendrier"
            checked: page.cfg_showCalendarPane
            onToggled: page.cfg_showCalendarPane = checked
        }
        QQC2.ComboBox {
            Kirigami.FormData.label: "Ordre"
            enabled: page.cfg_showNotificationsPane && page.cfg_showCalendarPane
            model: [{"text": "Notifications à gauche", "value": 0}, {"text": "Calendrier à gauche", "value": 1}]
            textRole: "text"
            valueRole: "value"
            currentIndex: Math.max(0, indexOfValue(page.cfg_paneOrder))
            onActivated: page.cfg_paneOrder = currentValue
        }
        QQC2.SpinBox {
            Kirigami.FormData.label: "Largeur (unités)"
            from: 18
            to: 90
            stepSize: 1
            editable: true
            value: page.cfg_popupWidth
            onValueModified: page.cfg_popupWidth = value
        }
        QQC2.SpinBox {
            Kirigami.FormData.label: "Hauteur (unités)"
            from: 12
            to: 60
            stepSize: 1
            editable: true
            value: page.cfg_popupHeight
            onValueModified: page.cfg_popupHeight = value
        }
        RowLayout {
            Kirigami.FormData.label: "Opacité du contenu"
            QQC2.Slider {
                Layout.preferredWidth: Kirigami.Units.gridUnit * 12
                from: 0
                to: 100
                stepSize: 1
                value: page.cfg_contentOpacity
                onMoved: page.cfg_contentOpacity = Math.round(value)
            }
            QQC2.Label {
                Layout.preferredWidth: Kirigami.Units.gridUnit * 3
                text: page.cfg_contentOpacity + " %"
            }
        }
        QQC2.Label {
            Layout.maximumWidth: Kirigami.Units.gridUnit * 24
            wrapMode: Text.Wrap
            opacity: 0.7
            font: Kirigami.Theme.smallFont
            text: "Le cadre de la fenêtre suit le thème Plasma (réglé dans les paramètres système)."
        }
    }
}
