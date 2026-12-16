import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM
import org.kde.kquickcontrols as KQuickControls

KCM.SimpleKCM {
    id: page

    property int cfg_iconSize
    property bool cfg_tintIcons
    property bool cfg_showLabels
    property int cfg_labelPosition
    property string cfg_fontFamily
    property int cfg_fontSize
    property int cfg_buttonPadding
    property int cfg_buttonSpacing
    property int cfg_buttonRadius
    property color cfg_buttonBgColor
    property bool cfg_buttonBgColorCustom
    property int cfg_buttonBgOpacity
    property color cfg_hoverColor
    property bool cfg_hoverColorCustom
    property int cfg_hoverOpacity
    property int cfg_pressedOpacity
    property int cfg_orientation
    property bool cfg_swapOrder
    property bool cfg_showTooltips
    property int cfg_widgetOpacity

    Kirigami.FormLayout {
        Kirigami.Separator {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: "Icônes"
        }
        QQC2.SpinBox {
            Kirigami.FormData.label: "Taille des icônes (px, 0 = automatique)"
            from: 0
            to: 64
            stepSize: 1
            editable: true
            value: page.cfg_iconSize
            onValueModified: page.cfg_iconSize = value
        }
        QQC2.CheckBox {
            text: "Colorer les icônes selon le thème (sinon couleurs d'origine)"
            checked: page.cfg_tintIcons
            onToggled: page.cfg_tintIcons = checked
        }
        Kirigami.Separator {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: "Texte"
        }
        QQC2.CheckBox {
            text: "Afficher un texte sur les boutons"
            checked: page.cfg_showLabels
            onToggled: page.cfg_showLabels = checked
        }
        QQC2.ComboBox {
            Kirigami.FormData.label: "Position du texte"
            enabled: page.cfg_showLabels
            model: [{"text": "À droite de l'icône", "value": 0}, {"text": "Sous l'icône", "value": 1}]
            textRole: "text"
            valueRole: "value"
            currentIndex: Math.max(0, indexOfValue(page.cfg_labelPosition))
            onActivated: page.cfg_labelPosition = currentValue
        }
        QQC2.ComboBox {
            Kirigami.FormData.label: "Police"
            enabled: page.cfg_showLabels
            Layout.preferredWidth: Kirigami.Units.gridUnit * 16
            model: ["Police du thème"].concat(Qt.fontFamilies())
            currentIndex: page.cfg_fontFamily === "" ? 0 : Math.max(0, find(page.cfg_fontFamily))
            onActivated: page.cfg_fontFamily = currentIndex === 0 ? "" : currentText
        }
        QQC2.SpinBox {
            Kirigami.FormData.label: "Taille du texte (pt, 0 = automatique)"
            enabled: page.cfg_showLabels
            from: 0
            to: 40
            stepSize: 1
            editable: true
            value: page.cfg_fontSize
            onValueModified: page.cfg_fontSize = value
        }
        Kirigami.Separator {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: "Boutons"
        }
        QQC2.SpinBox {
            Kirigami.FormData.label: "Marge intérieure (px)"
            from: 0
            to: 30
            stepSize: 1
            editable: true
            value: page.cfg_buttonPadding
            onValueModified: page.cfg_buttonPadding = value
        }
        QQC2.SpinBox {
            Kirigami.FormData.label: "Espace entre les boutons (px)"
            from: 0
            to: 40
            stepSize: 1
            editable: true
            value: page.cfg_buttonSpacing
            onValueModified: page.cfg_buttonSpacing = value
        }
        QQC2.SpinBox {
            Kirigami.FormData.label: "Arrondi (px)"
            from: 0
            to: 40
            stepSize: 1
            editable: true
            value: page.cfg_buttonRadius
            onValueModified: page.cfg_buttonRadius = value
        }
        RowLayout {
            Kirigami.FormData.label: "Couleur de fond"
            QQC2.CheckBox {
                text: "Personnalisée"
                checked: page.cfg_buttonBgColorCustom
                onToggled: page.cfg_buttonBgColorCustom = checked
            }
            KQuickControls.ColorButton {
                enabled: page.cfg_buttonBgColorCustom
                showAlphaChannel: false
                color: page.cfg_buttonBgColor
                onAccepted: c => page.cfg_buttonBgColor = c
            }
        }
        RowLayout {
            Kirigami.FormData.label: "Opacité du fond au repos"
            QQC2.Slider {
                Layout.preferredWidth: Kirigami.Units.gridUnit * 12
                from: 0
                to: 100
                stepSize: 1
                value: page.cfg_buttonBgOpacity
                onMoved: page.cfg_buttonBgOpacity = Math.round(value)
            }
            QQC2.Label {
                Layout.preferredWidth: Kirigami.Units.gridUnit * 3
                text: page.cfg_buttonBgOpacity + " %"
            }
        }
        RowLayout {
            Kirigami.FormData.label: "Couleur de survol / clic"
            QQC2.CheckBox {
                text: "Personnalisée"
                checked: page.cfg_hoverColorCustom
                onToggled: page.cfg_hoverColorCustom = checked
            }
            KQuickControls.ColorButton {
                enabled: page.cfg_hoverColorCustom
                showAlphaChannel: false
                color: page.cfg_hoverColor
                onAccepted: c => page.cfg_hoverColor = c
            }
        }
        RowLayout {
            Kirigami.FormData.label: "Opacité au survol"
            QQC2.Slider {
                Layout.preferredWidth: Kirigami.Units.gridUnit * 12
                from: 0
                to: 100
                stepSize: 1
                value: page.cfg_hoverOpacity
                onMoved: page.cfg_hoverOpacity = Math.round(value)
            }
            QQC2.Label {
                Layout.preferredWidth: Kirigami.Units.gridUnit * 3
                text: page.cfg_hoverOpacity + " %"
            }
        }
        RowLayout {
            Kirigami.FormData.label: "Opacité au clic"
            QQC2.Slider {
                Layout.preferredWidth: Kirigami.Units.gridUnit * 12
                from: 0
                to: 100
                stepSize: 1
                value: page.cfg_pressedOpacity
                onMoved: page.cfg_pressedOpacity = Math.round(value)
            }
            QQC2.Label {
                Layout.preferredWidth: Kirigami.Units.gridUnit * 3
                text: page.cfg_pressedOpacity + " %"
            }
        }
        Kirigami.Separator {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: "Disposition"
        }
        QQC2.ComboBox {
            Kirigami.FormData.label: "Orientation"
            model: [{"text": "Automatique (selon le panneau)", "value": 0}, {"text": "Horizontale", "value": 1}, {"text": "Verticale", "value": 2}]
            textRole: "text"
            valueRole: "value"
            currentIndex: Math.max(0, indexOfValue(page.cfg_orientation))
            onActivated: page.cfg_orientation = currentValue
        }
        QQC2.CheckBox {
            text: "Inverser l'ordre des boutons"
            checked: page.cfg_swapOrder
            onToggled: page.cfg_swapOrder = checked
        }
        QQC2.CheckBox {
            text: "Afficher les infobulles"
            checked: page.cfg_showTooltips
            onToggled: page.cfg_showTooltips = checked
        }
        RowLayout {
            Kirigami.FormData.label: "Opacité globale du widget"
            QQC2.Slider {
                Layout.preferredWidth: Kirigami.Units.gridUnit * 12
                from: 0
                to: 100
                stepSize: 1
                value: page.cfg_widgetOpacity
                onMoved: page.cfg_widgetOpacity = Math.round(value)
            }
            QQC2.Label {
                Layout.preferredWidth: Kirigami.Units.gridUnit * 3
                text: page.cfg_widgetOpacity + " %"
            }
        }
    }
}
