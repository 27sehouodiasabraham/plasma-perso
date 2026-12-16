import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM
import org.kde.kquickcontrols as KQuickControls

KCM.SimpleKCM {
    id: page

    property int cfg_firstDayOfWeek
    property bool cfg_showWeekNumbers
    property bool cfg_showOtherMonthDays
    property bool cfg_showDateHeader
    property int cfg_monthFormat
    property int cfg_weekdayLetters
    property int cfg_todayShape
    property color cfg_todayColor
    property bool cfg_todayColorCustom
    property int cfg_cellSize

    Kirigami.FormLayout {
        QQC2.ComboBox {
            Kirigami.FormData.label: "Premier jour de la semaine"
            model: [{"text": "Langue du système", "value": -1}, {"text": "Lundi", "value": 1}, {"text": "Mardi", "value": 2}, {"text": "Mercredi", "value": 3}, {"text": "Jeudi", "value": 4}, {"text": "Vendredi", "value": 5}, {"text": "Samedi", "value": 6}, {"text": "Dimanche", "value": 7}]
            textRole: "text"
            valueRole: "value"
            currentIndex: Math.max(0, indexOfValue(page.cfg_firstDayOfWeek))
            onActivated: page.cfg_firstDayOfWeek = currentValue
        }
        QQC2.CheckBox {
            text: "Afficher les numéros de semaine"
            checked: page.cfg_showWeekNumbers
            onToggled: page.cfg_showWeekNumbers = checked
        }
        QQC2.CheckBox {
            text: "Afficher les jours des mois voisins"
            checked: page.cfg_showOtherMonthDays
            onToggled: page.cfg_showOtherMonthDays = checked
        }
        QQC2.CheckBox {
            text: "Afficher la date sélectionnée en haut"
            checked: page.cfg_showDateHeader
            onToggled: page.cfg_showDateHeader = checked
        }
        QQC2.ComboBox {
            Kirigami.FormData.label: "En-tête du mois"
            model: [{"text": "décembre 2026", "value": 0}, {"text": "décembre", "value": 1}, {"text": "déc. 2026", "value": 2}]
            textRole: "text"
            valueRole: "value"
            currentIndex: Math.max(0, indexOfValue(page.cfg_monthFormat))
            onActivated: page.cfg_monthFormat = currentValue
        }
        QQC2.ComboBox {
            Kirigami.FormData.label: "Noms des jours"
            model: [{"text": "Une lettre (L M M…)", "value": 0}, {"text": "Abrégés (lun. mar.…)", "value": 1}]
            textRole: "text"
            valueRole: "value"
            currentIndex: Math.max(0, indexOfValue(page.cfg_weekdayLetters))
            onActivated: page.cfg_weekdayLetters = currentValue
        }
        QQC2.ComboBox {
            Kirigami.FormData.label: "Forme du jour courant"
            model: [{"text": "Cercle", "value": 0}, {"text": "Carré arrondi", "value": 1}]
            textRole: "text"
            valueRole: "value"
            currentIndex: Math.max(0, indexOfValue(page.cfg_todayShape))
            onActivated: page.cfg_todayShape = currentValue
        }
        RowLayout {
            Kirigami.FormData.label: "Couleur du jour courant"
            QQC2.CheckBox {
                text: "Personnalisée"
                checked: page.cfg_todayColorCustom
                onToggled: page.cfg_todayColorCustom = checked
            }
            KQuickControls.ColorButton {
                enabled: page.cfg_todayColorCustom
                showAlphaChannel: false
                color: page.cfg_todayColor
                onAccepted: c => page.cfg_todayColor = c
            }
        }
        QQC2.SpinBox {
            Kirigami.FormData.label: "Hauteur des cases (px)"
            from: 22
            to: 64
            stepSize: 1
            editable: true
            value: page.cfg_cellSize
            onValueModified: page.cfg_cellSize = value
        }
    }
}
