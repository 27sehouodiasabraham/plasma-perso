import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

Kirigami.FormLayout {
    property alias cfg_passwordPlaceholder: placeholderField.text
    property alias cfg_demoPassword: demoPassField.text
    property alias cfg_accentColor: accentField.text
    property alias cfg_cardBgColor: cardColorField.text
    property alias cfg_cardOpacity: cardOpacitySlider.value
    property alias cfg_cardRadius: cardRadiusSpin.value
    property alias cfg_cardWidth: cardWidthSpin.value
    property alias cfg_showPowerButton: showPowerCheck.checked

    Kirigami.Separator {
        Kirigami.FormData.isSection: true
        Kirigami.FormData.label: qsTr("Carte et champ mot de passe")
    }

    QQC2.TextField {
        id: placeholderField
        Kirigami.FormData.label: qsTr("Texte indicatif :")
        placeholderText: "Пароль"
    }

    QQC2.TextField {
        id: demoPassField
        Kirigami.FormData.label: qsTr("Mot de passe (vide = libre) :")
        placeholderText: qsTr("Optionnel pour tester une erreur")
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

    RowLayout {
        Kirigami.FormData.label: qsTr("Couleur de la carte (hex) :")
        QQC2.TextField {
            id: cardColorField
            placeholderText: "#586a74"
        }
        Rectangle {
            width: 24
            height: 24
            radius: 6
            color: cardColorField.text
            border.color: "#ffffff44"
            border.width: 1
        }
    }

    RowLayout {
        Kirigami.FormData.label: qsTr("Opacité de la carte :")
        QQC2.Slider {
            id: cardOpacitySlider
            from: 10
            to: 95
            stepSize: 1
            Layout.fillWidth: true
        }
        QQC2.Label {
            text: Math.round(cardOpacitySlider.value) + " %"
        }
    }

    QQC2.SpinBox {
        id: cardRadiusSpin
        Kirigami.FormData.label: qsTr("Arrondi de la carte (px) :")
        from: 0
        to: 36
    }

    QQC2.SpinBox {
        id: cardWidthSpin
        Kirigami.FormData.label: qsTr("Largeur de la carte (px) :")
        from: 240
        to: 480
    }

    Kirigami.Separator {
        Kirigami.FormData.isSection: true
        Kirigami.FormData.label: qsTr("Options")
    }

    QQC2.CheckBox {
        id: showPowerCheck
        Kirigami.FormData.label: qsTr("Alimentation :")
        text: qsTr("Afficher le bouton d'alimentation en bas à droite")
    }
}
