import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.kquickcontrols as KQuickControls

Kirigami.FormLayout {
    id: page

    property string cfg_panelIcon
    property color cfg_accentColor
    property color cfg_bgColor
    property int cfg_bgOpacity
    property int cfg_cardRadius
    property bool cfg_showTooltips

    KQuickControls.ColorButton {
        Kirigami.FormData.label: qsTr("Couleur d'accent :")
        showAlphaChannel: false
        color: page.cfg_accentColor
        onAccepted: function(c) { page.cfg_accentColor = c; }
    }

    KQuickControls.ColorButton {
        Kirigami.FormData.label: qsTr("Couleur de fond :")
        showAlphaChannel: false
        color: page.cfg_bgColor
        onAccepted: function(c) { page.cfg_bgColor = c; }
    }

    RowLayout {
        Kirigami.FormData.label: qsTr("Opacité du verre :")
        QQC2.Slider {
            Layout.preferredWidth: Kirigami.Units.gridUnit * 12
            from: 20
            to: 100
            stepSize: 1
            value: page.cfg_bgOpacity
            onMoved: page.cfg_bgOpacity = Math.round(value)
        }
        QQC2.Label {
            Layout.preferredWidth: Kirigami.Units.gridUnit * 3
            text: page.cfg_bgOpacity + " %"
        }
    }

    QQC2.SpinBox {
        Kirigami.FormData.label: qsTr("Arrondi des cartes (px) :")
        from: 4
        to: 24
        editable: true
        value: page.cfg_cardRadius
        onValueModified: page.cfg_cardRadius = value
    }

    QQC2.TextField {
        Kirigami.FormData.label: qsTr("Icône du panneau :")
        Layout.preferredWidth: Kirigami.Units.gridUnit * 14
        text: page.cfg_panelIcon
        onTextEdited: page.cfg_panelIcon = text
    }

    QQC2.CheckBox {
        Kirigami.FormData.label: qsTr("Infobulles :")
        text: qsTr("Afficher les infobulles sur les zones")
        checked: page.cfg_showTooltips
        onToggled: page.cfg_showTooltips = checked
    }
}
