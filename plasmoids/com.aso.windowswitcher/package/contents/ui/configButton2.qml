import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM
import org.kde.kquickcontrols as KQuickControls

KCM.SimpleKCM {
    id: page

    property bool cfg_b2Enabled
    property int cfg_b2Kind
    property string cfg_b2Action
    property string cfg_b2Command
    property string cfg_b2Icon
    property string cfg_b2Tooltip
    property string cfg_b2Label
    property color cfg_b2IconColor
    property bool cfg_b2IconColorCustom

    Kirigami.FormLayout {
        QQC2.CheckBox {
            text: "Afficher ce bouton"
            checked: page.cfg_b2Enabled
            onToggled: page.cfg_b2Enabled = checked
        }
        QQC2.ComboBox {
            Kirigami.FormData.label: "Type d'action"
            enabled: page.cfg_b2Enabled
            model: [{"text": "Effet KWin", "value": 0}, {"text": "Commande personnalisée", "value": 1}]
            textRole: "text"
            valueRole: "value"
            currentIndex: Math.max(0, indexOfValue(page.cfg_b2Kind))
            onActivated: page.cfg_b2Kind = currentValue
        }
        QQC2.ComboBox {
            Kirigami.FormData.label: "Effet KWin"
            enabled: page.cfg_b2Enabled && page.cfg_b2Kind === 0
            model: [{"text": "Toutes les fenêtres (tous les bureaux)", "value": "ExposeAll"}, {"text": "Grille des bureaux et de leurs fenêtres", "value": "Grid View"}, {"text": "Vue d'ensemble", "value": "Overview"}, {"text": "Fenêtres du bureau actuel", "value": "Expose"}, {"text": "Fenêtres de l'application active", "value": "ExposeClass"}, {"text": "Afficher le bureau", "value": "Show Desktop"}]
            textRole: "text"
            valueRole: "value"
            currentIndex: Math.max(0, indexOfValue(page.cfg_b2Action))
            onActivated: page.cfg_b2Action = currentValue
        }
        QQC2.TextField {
            Kirigami.FormData.label: "Commande"
            enabled: page.cfg_b2Enabled && page.cfg_b2Kind === 1
            Layout.preferredWidth: Kirigami.Units.gridUnit * 16
            placeholderText: "ex. krunner"
            text: page.cfg_b2Command
            onTextEdited: page.cfg_b2Command = text
        }
        QQC2.Label {
            Layout.maximumWidth: Kirigami.Units.gridUnit * 24
            wrapMode: Text.Wrap
            opacity: 0.7
            font: Kirigami.Theme.smallFont
            text: "La commande est lancée telle quelle dans un shell (ex. : krunner, kcmshell6 kcm_kwin_virtualdesktops, firefox)."
            visible: page.cfg_b2Enabled && page.cfg_b2Kind === 1
        }
        IconChooser {
            Kirigami.FormData.label: "Icône (vide = selon l'action)"
            enabled: page.cfg_b2Enabled
            iconName: page.cfg_b2Icon
            defaultIcon: "window-duplicate"
            onPicked: name => page.cfg_b2Icon = name
        }
        QQC2.TextField {
            Kirigami.FormData.label: "Infobulle (vide = automatique)"
            enabled: page.cfg_b2Enabled
            Layout.preferredWidth: Kirigami.Units.gridUnit * 16
            placeholderText: ""
            text: page.cfg_b2Tooltip
            onTextEdited: page.cfg_b2Tooltip = text
        }
        QQC2.TextField {
            Kirigami.FormData.label: "Texte du bouton (vide = automatique)"
            enabled: page.cfg_b2Enabled
            Layout.preferredWidth: Kirigami.Units.gridUnit * 16
            placeholderText: ""
            text: page.cfg_b2Label
            onTextEdited: page.cfg_b2Label = text
        }
        RowLayout {
            Kirigami.FormData.label: "Couleur de l'icône"
            enabled: page.cfg_b2Enabled
            QQC2.CheckBox {
                text: "Personnalisée"
                checked: page.cfg_b2IconColorCustom
                onToggled: page.cfg_b2IconColorCustom = checked
            }
            KQuickControls.ColorButton {
                enabled: page.cfg_b2IconColorCustom
                showAlphaChannel: false
                color: page.cfg_b2IconColor
                onAccepted: c => page.cfg_b2IconColor = c
            }
        }
    }
}
