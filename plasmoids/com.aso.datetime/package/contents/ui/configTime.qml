import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    id: page

    property bool cfg_showTime
    property int cfg_timeFormatMode
    property bool cfg_showSeconds
    property string cfg_timeCustomFormat
    property bool cfg_showDate
    property int cfg_dateFormatMode
    property string cfg_dateCustomFormat
    property int cfg_layoutMode
    property bool cfg_dateBeforeTime
    property int cfg_separatorSpacing

    Kirigami.FormLayout {
        Kirigami.Separator {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: "Heure"
        }
        QQC2.CheckBox {
            text: "Afficher l'heure"
            checked: page.cfg_showTime
            onToggled: page.cfg_showTime = checked
        }
        QQC2.ComboBox {
            Kirigami.FormData.label: "Format"
            enabled: page.cfg_showTime
            model: [{"text": "24 heures (15:10)", "value": 0}, {"text": "12 heures (3:10 PM)", "value": 1}, {"text": "Personnalisé", "value": 2}]
            textRole: "text"
            valueRole: "value"
            currentIndex: Math.max(0, indexOfValue(page.cfg_timeFormatMode))
            onActivated: page.cfg_timeFormatMode = currentValue
        }
        QQC2.CheckBox {
            enabled: page.cfg_showTime && page.cfg_timeFormatMode !== 2
            text: "Afficher les secondes"
            checked: page.cfg_showSeconds
            onToggled: page.cfg_showSeconds = checked
        }
        QQC2.TextField {
            Kirigami.FormData.label: "Format personnalisé"
            enabled: page.cfg_showTime && page.cfg_timeFormatMode === 2
            Layout.preferredWidth: Kirigami.Units.gridUnit * 16
            placeholderText: ""
            text: page.cfg_timeCustomFormat
            onTextEdited: page.cfg_timeCustomFormat = text
        }
        QQC2.Label {
            Layout.maximumWidth: Kirigami.Units.gridUnit * 24
            wrapMode: Text.Wrap
            opacity: 0.7
            font: Kirigami.Theme.smallFont
            text: "Codes : H ou HH = heures (24 h), h ou hh = heures (12 h), mm = minutes, ss = secondes, AP = AM/PM. Exemple : HH:mm:ss"
            visible: page.cfg_showTime && page.cfg_timeFormatMode === 2
        }
        Kirigami.Separator {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: "Date"
        }
        QQC2.CheckBox {
            text: "Afficher la date"
            checked: page.cfg_showDate
            onToggled: page.cfg_showDate = checked
        }
        QQC2.ComboBox {
            Kirigami.FormData.label: "Format"
            enabled: page.cfg_showDate
            model: [{"text": "Court (15 déc.)", "value": 0}, {"text": "Moyen (mar. 15 déc.)", "value": 1}, {"text": "Long (mardi 15 décembre)", "value": 2}, {"text": "Numérique (15/12/2026)", "value": 3}, {"text": "Personnalisé", "value": 4}]
            textRole: "text"
            valueRole: "value"
            currentIndex: Math.max(0, indexOfValue(page.cfg_dateFormatMode))
            onActivated: page.cfg_dateFormatMode = currentValue
        }
        QQC2.TextField {
            Kirigami.FormData.label: "Format personnalisé"
            enabled: page.cfg_showDate && page.cfg_dateFormatMode === 4
            Layout.preferredWidth: Kirigami.Units.gridUnit * 16
            placeholderText: ""
            text: page.cfg_dateCustomFormat
            onTextEdited: page.cfg_dateCustomFormat = text
        }
        QQC2.Label {
            Layout.maximumWidth: Kirigami.Units.gridUnit * 24
            wrapMode: Text.Wrap
            opacity: 0.7
            font: Kirigami.Theme.smallFont
            text: "Codes : d / dd = jour, ddd / dddd = jour de la semaine (court / long), M / MM = mois en chiffres, MMM / MMMM = mois en lettres, yy / yyyy = année. Exemple : dddd d MMMM yyyy"
            visible: page.cfg_showDate && page.cfg_dateFormatMode === 4
        }
        Kirigami.Separator {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: "Disposition"
        }
        QQC2.ComboBox {
            Kirigami.FormData.label: "Disposition"
            model: [{"text": "Sur une ligne", "value": 0}, {"text": "Deux lignes : date au-dessus", "value": 1}, {"text": "Deux lignes : heure au-dessus", "value": 2}]
            textRole: "text"
            valueRole: "value"
            currentIndex: Math.max(0, indexOfValue(page.cfg_layoutMode))
            onActivated: page.cfg_layoutMode = currentValue
        }
        QQC2.CheckBox {
            enabled: page.cfg_layoutMode === 0
            text: "Date avant l'heure"
            checked: page.cfg_dateBeforeTime
            onToggled: page.cfg_dateBeforeTime = checked
        }
        QQC2.SpinBox {
            Kirigami.FormData.label: "Espace entre date et heure (px)"
            from: 0
            to: 60
            stepSize: 1
            editable: true
            value: page.cfg_separatorSpacing
            onValueModified: page.cfg_separatorSpacing = value
        }
    }
}
