import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM
import org.kde.kquickcontrols as KQuickControls

KCM.SimpleKCM {
    id: page

    property int cfg_popupWidth
    property int cfg_popupHeight
    property int cfg_contentOpacity
    property int cfg_tileHeight
    property int cfg_tileRadius
    property int cfg_tileOpacity
    property color cfg_activeColor
    property bool cfg_activeColorCustom
    property bool cfg_tintIcons
    property color cfg_iconColor
    property bool cfg_iconColorCustom
    property string cfg_fontFamily
    property int cfg_fontSize

    Kirigami.FormLayout {
        Kirigami.Separator {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: "Fenêtre"
        }
        QQC2.SpinBox {
            Kirigami.FormData.label: "Largeur (unités)"
            from: 16
            to: 60
            stepSize: 1
            editable: true
            value: page.cfg_popupWidth
            onValueModified: page.cfg_popupWidth = value
        }
        QQC2.SpinBox {
            Kirigami.FormData.label: "Hauteur (unités)"
            from: 14
            to: 70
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
            text: "La fenêtre s'adapte automatiquement au contenu et à l'écran pour éviter tout débordement. Le cadre suit le thème Plasma."
        }
        Kirigami.Separator {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: "Tuiles"
        }
        QQC2.SpinBox {
            Kirigami.FormData.label: "Hauteur (px)"
            from: 34
            to: 110
            stepSize: 1
            editable: true
            value: page.cfg_tileHeight
            onValueModified: page.cfg_tileHeight = value
        }
        QQC2.SpinBox {
            Kirigami.FormData.label: "Arrondi (px)"
            from: 0
            to: 40
            stepSize: 1
            editable: true
            value: page.cfg_tileRadius
            onValueModified: page.cfg_tileRadius = value
        }
        RowLayout {
            Kirigami.FormData.label: "Opacité du fond des tuiles inactives"
            QQC2.Slider {
                Layout.preferredWidth: Kirigami.Units.gridUnit * 12
                from: 0
                to: 100
                stepSize: 1
                value: page.cfg_tileOpacity
                onMoved: page.cfg_tileOpacity = Math.round(value)
            }
            QQC2.Label {
                Layout.preferredWidth: Kirigami.Units.gridUnit * 3
                text: page.cfg_tileOpacity + " %"
            }
        }
        RowLayout {
            Kirigami.FormData.label: "Couleur des tuiles actives"
            QQC2.CheckBox {
                text: "Personnalisée"
                checked: page.cfg_activeColorCustom
                onToggled: page.cfg_activeColorCustom = checked
            }
            KQuickControls.ColorButton {
                enabled: page.cfg_activeColorCustom
                showAlphaChannel: false
                color: page.cfg_activeColor
                onAccepted: c => page.cfg_activeColor = c
            }
        }
        Kirigami.Separator {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: "Icônes"
        }
        QQC2.CheckBox {
            text: "Colorer les icônes selon le thème (sinon couleurs d'origine)"
            checked: page.cfg_tintIcons
            onToggled: page.cfg_tintIcons = checked
        }
        RowLayout {
            Kirigami.FormData.label: "Couleur des icônes"
            enabled: page.cfg_tintIcons
            QQC2.CheckBox {
                text: "Personnalisée"
                checked: page.cfg_iconColorCustom
                onToggled: page.cfg_iconColorCustom = checked
            }
            KQuickControls.ColorButton {
                enabled: page.cfg_iconColorCustom
                showAlphaChannel: false
                color: page.cfg_iconColor
                onAccepted: c => page.cfg_iconColor = c
            }
        }
        Kirigami.Separator {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: "Texte"
        }
        QQC2.ComboBox {
            Kirigami.FormData.label: "Police"
            Layout.preferredWidth: Kirigami.Units.gridUnit * 16
            model: ["Police du thème"].concat(Qt.fontFamilies())
            currentIndex: page.cfg_fontFamily === "" ? 0 : Math.max(0, find(page.cfg_fontFamily))
            onActivated: page.cfg_fontFamily = currentIndex === 0 ? "" : currentText
        }
        QQC2.SpinBox {
            Kirigami.FormData.label: "Taille du texte (pt, 0 = automatique)"
            from: 0
            to: 40
            stepSize: 1
            editable: true
            value: page.cfg_fontSize
            onValueModified: page.cfg_fontSize = value
        }
    }
}
