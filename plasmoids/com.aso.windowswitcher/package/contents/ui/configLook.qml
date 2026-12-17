import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.kquickcontrols as KQuickControls

Kirigami.FormLayout {
    id: page

    property bool cfg_glassContainerEnabled
    property color cfg_glassBgColor
    property int cfg_glassOpacity
    property color cfg_accentColor
    property bool cfg_showBorder
    property int cfg_pillRadius
    property int cfg_pillPadding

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

    Kirigami.Separator {
        Kirigami.FormData.isSection: true
        Kirigami.FormData.label: qsTr("Îlot vitré flottant")
    }

    QQC2.CheckBox {
        Kirigami.FormData.label: qsTr("Conteneur :")
        text: qsTr("Activer l'îlot vitré flottant (harmonisé avec le bureau)")
        checked: page.cfg_glassContainerEnabled
        onToggled: page.cfg_glassContainerEnabled = checked
    }

    KQuickControls.ColorButton {
        Kirigami.FormData.label: qsTr("Couleur de l'îlot :")
        enabled: page.cfg_glassContainerEnabled
        showAlphaChannel: false
        color: page.cfg_glassBgColor
        onAccepted: function(c) { page.cfg_glassBgColor = c; }
    }

    RowLayout {
        Kirigami.FormData.label: qsTr("Opacité du verre :")
        enabled: page.cfg_glassContainerEnabled
        QQC2.Slider {
            Layout.preferredWidth: Kirigami.Units.gridUnit * 12
            from: 0
            to: 100
            stepSize: 1
            value: page.cfg_glassOpacity
            onMoved: page.cfg_glassOpacity = Math.round(value)
        }
        QQC2.Label {
            Layout.preferredWidth: Kirigami.Units.gridUnit * 3
            text: page.cfg_glassOpacity + " %"
        }
    }

    KQuickControls.ColorButton {
        Kirigami.FormData.label: qsTr("Couleur d'accent :")
        showAlphaChannel: false
        color: page.cfg_accentColor
        onAccepted: function(c) { page.cfg_accentColor = c; }
    }

    QQC2.CheckBox {
        text: qsTr("Afficher la bordure vitrée fine (1 px)")
        enabled: page.cfg_glassContainerEnabled
        checked: page.cfg_showBorder
        onToggled: page.cfg_showBorder = checked
    }

    QQC2.SpinBox {
        Kirigami.FormData.label: qsTr("Arrondi de l'îlot (px) :")
        enabled: page.cfg_glassContainerEnabled
        from: 0
        to: 40
        stepSize: 1
        editable: true
        value: page.cfg_pillRadius
        onValueModified: page.cfg_pillRadius = value
    }

    QQC2.SpinBox {
        Kirigami.FormData.label: qsTr("Marge de l'îlot (px) :")
        enabled: page.cfg_glassContainerEnabled
        from: 0
        to: 24
        stepSize: 1
        editable: true
        value: page.cfg_pillPadding
        onValueModified: page.cfg_pillPadding = value
    }

    Kirigami.Separator {
        Kirigami.FormData.isSection: true
        Kirigami.FormData.label: qsTr("Icônes")
    }

    QQC2.SpinBox {
        Kirigami.FormData.label: qsTr("Taille des icônes (px, 0 = auto) :")
        from: 0
        to: 64
        stepSize: 1
        editable: true
        value: page.cfg_iconSize
        onValueModified: page.cfg_iconSize = value
    }

    QQC2.CheckBox {
        text: qsTr("Colorer les icônes selon le thème")
        checked: page.cfg_tintIcons
        onToggled: page.cfg_tintIcons = checked
    }

    Kirigami.Separator {
        Kirigami.FormData.isSection: true
        Kirigami.FormData.label: qsTr("Texte")
    }

    QQC2.CheckBox {
        text: qsTr("Afficher un texte sur les boutons")
        checked: page.cfg_showLabels
        onToggled: page.cfg_showLabels = checked
    }

    QQC2.ComboBox {
        Kirigami.FormData.label: qsTr("Position du texte :")
        enabled: page.cfg_showLabels
        model: [
            { text: qsTr("À droite de l'icône"), value: 0 },
            { text: qsTr("Sous l'icône"), value: 1 }
        ]
        textRole: "text"
        valueRole: "value"
        currentIndex: Math.max(0, indexOfValue(page.cfg_labelPosition))
        onActivated: page.cfg_labelPosition = currentValue
    }

    QQC2.ComboBox {
        Kirigami.FormData.label: qsTr("Police :")
        enabled: page.cfg_showLabels
        Layout.preferredWidth: Kirigami.Units.gridUnit * 16
        model: [qsTr("Police du thème")].concat(Qt.fontFamilies())
        currentIndex: page.cfg_fontFamily === "" ? 0 : Math.max(0, find(page.cfg_fontFamily))
        onActivated: page.cfg_fontFamily = currentIndex === 0 ? "" : currentText
    }

    QQC2.SpinBox {
        Kirigami.FormData.label: qsTr("Taille du texte (pt, 0 = auto) :")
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
        Kirigami.FormData.label: qsTr("Boutons")
    }

    QQC2.SpinBox {
        Kirigami.FormData.label: qsTr("Marge intérieure (px) :")
        from: 0
        to: 30
        stepSize: 1
        editable: true
        value: page.cfg_buttonPadding
        onValueModified: page.cfg_buttonPadding = value
    }

    QQC2.SpinBox {
        Kirigami.FormData.label: qsTr("Espace entre éléments (px) :")
        from: 0
        to: 40
        stepSize: 1
        editable: true
        value: page.cfg_buttonSpacing
        onValueModified: page.cfg_buttonSpacing = value
    }

    QQC2.SpinBox {
        Kirigami.FormData.label: qsTr("Arrondi des boutons (px) :")
        from: 0
        to: 40
        stepSize: 1
        editable: true
        value: page.cfg_buttonRadius
        onValueModified: page.cfg_buttonRadius = value
    }

    RowLayout {
        Kirigami.FormData.label: qsTr("Fond au repos :")
        QQC2.CheckBox {
            text: qsTr("Personnalisée")
            checked: page.cfg_buttonBgColorCustom
            onToggled: page.cfg_buttonBgColorCustom = checked
        }
        KQuickControls.ColorButton {
            enabled: page.cfg_buttonBgColorCustom
            showAlphaChannel: false
            color: page.cfg_buttonBgColor
            onAccepted: function(c) { page.cfg_buttonBgColor = c; }
        }
    }

    RowLayout {
        Kirigami.FormData.label: qsTr("Opacité au repos :")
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
        Kirigami.FormData.label: qsTr("Couleur de survol :")
        QQC2.CheckBox {
            text: qsTr("Personnalisée")
            checked: page.cfg_hoverColorCustom
            onToggled: page.cfg_hoverColorCustom = checked
        }
        KQuickControls.ColorButton {
            enabled: page.cfg_hoverColorCustom
            showAlphaChannel: false
            color: page.cfg_hoverColor
            onAccepted: function(c) { page.cfg_hoverColor = c; }
        }
    }

    RowLayout {
        Kirigami.FormData.label: qsTr("Opacité au survol :")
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
        Kirigami.FormData.label: qsTr("Opacité au clic :")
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
        Kirigami.FormData.label: qsTr("Disposition")
    }

    QQC2.ComboBox {
        Kirigami.FormData.label: qsTr("Orientation :")
        model: [
            { text: qsTr("Automatique (selon le panneau)"), value: 0 },
            { text: qsTr("Horizontale"), value: 1 },
            { text: qsTr("Verticale"), value: 2 }
        ]
        textRole: "text"
        valueRole: "value"
        currentIndex: Math.max(0, indexOfValue(page.cfg_orientation))
        onActivated: page.cfg_orientation = currentValue
    }

    QQC2.CheckBox {
        text: qsTr("Inverser l'ordre des boutons")
        checked: page.cfg_swapOrder
        onToggled: page.cfg_swapOrder = checked
    }

    QQC2.CheckBox {
        text: qsTr("Afficher les infobulles")
        checked: page.cfg_showTooltips
        onToggled: page.cfg_showTooltips = checked
    }

    RowLayout {
        Kirigami.FormData.label: qsTr("Opacité globale :")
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
