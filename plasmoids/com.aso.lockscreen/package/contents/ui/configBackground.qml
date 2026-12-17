import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

Kirigami.FormLayout {
    property alias cfg_backgroundTintColor: bgTintField.text
    property alias cfg_backgroundOpacity: bgOpacitySlider.value

    Kirigami.Separator {
        Kirigami.FormData.isSection: true
        Kirigami.FormData.label: qsTr("Arrière-plan transparent opaque")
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
        Kirigami.FormData.label: qsTr("Opacité du fond :")
        QQC2.Slider {
            id: bgOpacitySlider
            from: 0
            to: 100
            stepSize: 1
            Layout.fillWidth: true
        }
        QQC2.Label {
            text: Math.round(bgOpacitySlider.value) + " %"
        }
    }
}
