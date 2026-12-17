import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

Kirigami.FormLayout {
    property alias cfg_backgroundTintColor: bgTintField.text
    property alias cfg_backgroundOpacity: bgOpacitySlider.value
    property alias cfg_cardBgColor: cardColorField.text
    property alias cfg_cardOpacity: cardOpacitySlider.value
    property alias cfg_accentColor: accentField.text
    property alias cfg_cardRadius: cardRadiusSpin.value
    property alias cfg_popupWidth: widthSpin.value
    property alias cfg_popupHeight: heightSpin.value

    Kirigami.Separator {
        Kirigami.FormData.isSection: true
        Kirigami.FormData.label: qsTr("Voile transparent opaque et carte")
    }

    RowLayout {
        Kirigami.FormData.label: qsTr("Teinte du voile (hex) :")
        QQC2.TextField {
            id: bgTintField
            placeholderText: "#050d10"
        }
        Rectangle {
            width: 24
            height: 24
            radius: 6
            color: bgTintField.text
            border.color: "#ffffff44"
            border.width: 1
        }
    }

    RowLayout {
        Kirigami.FormData.label: qsTr("Opacité du voile :")
        QQC2.Slider {
            id: bgOpacitySlider
            from: 15
            to: 98
            stepSize: 1
            Layout.fillWidth: true
        }
        QQC2.Label {
            text: Math.round(bgOpacitySlider.value) + " %"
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
            to: 90
            stepSize: 1
            Layout.fillWidth: true
        }
        QQC2.Label {
            text: Math.round(cardOpacitySlider.value) + " %"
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

    QQC2.SpinBox {
        id: cardRadiusSpin
        Kirigami.FormData.label: qsTr("Arrondi des coins (px) :")
        from: 0
        to: 32
    }

    QQC2.SpinBox {
        id: widthSpin
        Kirigami.FormData.label: qsTr("Largeur par défaut (px) :")
        from: 560
        to: 1100
    }

    QQC2.SpinBox {
        id: heightSpin
        Kirigami.FormData.label: qsTr("Hauteur par défaut (px) :")
        from: 420
        to: 820
    }
}
