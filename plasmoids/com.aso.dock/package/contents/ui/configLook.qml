import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

Kirigami.FormLayout {
    property alias cfg_iconSize: iconSizeSpin.value
    property alias cfg_itemSpacing: spacingSpin.value
    property alias cfg_dockPadding: paddingSpin.value
    property alias cfg_dockRadius: radiusSpin.value
    property alias cfg_dockBgColor: bgColorField.text
    property alias cfg_dockOpacity: opacitySlider.value
    property alias cfg_accentColor: accentField.text
    property alias cfg_showBorder: borderCheck.checked

    Kirigami.Separator {
        Kirigami.FormData.isSection: true
        Kirigami.FormData.label: qsTr("Dimensions du dock")
    }

    QQC2.SpinBox {
        id: iconSizeSpin
        Kirigami.FormData.label: qsTr("Taille des icônes (px) :")
        from: 28
        to: 72
    }

    QQC2.SpinBox {
        id: spacingSpin
        Kirigami.FormData.label: qsTr("Espacement entre icônes (px) :")
        from: 2
        to: 24
    }

    QQC2.SpinBox {
        id: paddingSpin
        Kirigami.FormData.label: qsTr("Marges internes (px) :")
        from: 4
        to: 24
    }

    QQC2.SpinBox {
        id: radiusSpin
        Kirigami.FormData.label: qsTr("Arrondi de l'îlot (px) :")
        from: 0
        to: 36
    }

    Kirigami.Separator {
        Kirigami.FormData.isSection: true
        Kirigami.FormData.label: qsTr("Couleurs et transparence")
    }

    RowLayout {
        Kirigami.FormData.label: qsTr("Couleur de fond (hex) :")
        QQC2.TextField {
            id: bgColorField
            placeholderText: "#0b161c"
        }
        Rectangle {
            width: 24
            height: 24
            radius: 6
            color: bgColorField.text
            border.color: "#ffffff44"
            border.width: 1
        }
    }

    RowLayout {
        Kirigami.FormData.label: qsTr("Opacité du dock :")
        QQC2.Slider {
            id: opacitySlider
            from: 10
            to: 98
            stepSize: 1
            Layout.fillWidth: true
        }
        QQC2.Label {
            text: Math.round(opacitySlider.value) + " %"
        }
    }

    RowLayout {
        Kirigami.FormData.label: qsTr("Couleur d'accent (hex) :")
        QQC2.TextField {
            id: accentField
            placeholderText: "#45d0db"
        }
        Rectangle {
            width: 24
            height: 24
            radius: 12
            color: accentField.text
            border.color: "#ffffff44"
            border.width: 1
        }
    }

    QQC2.CheckBox {
        id: borderCheck
        Kirigami.FormData.label: qsTr("Bordure :")
        text: qsTr("Afficher la bordure vitrée fine (1 px)")
    }
}
