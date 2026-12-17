import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

Kirigami.FormLayout {
    property alias cfg_minimizeOnActiveClick: minCheck.checked
    property alias cfg_middleClickAction: middleCombo.currentIndex
    property alias cfg_hoverZoomEnabled: zoomCheck.checked
    property alias cfg_showTooltips: tooltipCheck.checked

    Kirigami.Separator {
        Kirigami.FormData.isSection: true
        Kirigami.FormData.label: qsTr("Interactions souris")
    }

    QQC2.CheckBox {
        id: minCheck
        Kirigami.FormData.label: qsTr("Clic gauche :")
        text: qsTr("Minimiser la fenêtre active au clic")
    }

    QQC2.ComboBox {
        id: middleCombo
        Kirigami.FormData.label: qsTr("Clic milieu :")
        model: [
            qsTr("Ouvrir une nouvelle instance"),
            qsTr("Fermer la fenêtre"),
            qsTr("Minimiser / Restaurer")
        ]
    }

    Kirigami.Separator {
        Kirigami.FormData.isSection: true
        Kirigami.FormData.label: qsTr("Survol")
    }

    QQC2.CheckBox {
        id: zoomCheck
        Kirigami.FormData.label: qsTr("Animation :")
        text: qsTr("Agrandir légèrement l'icône au survol")
    }

    QQC2.CheckBox {
        id: tooltipCheck
        text: qsTr("Afficher le nom de l'application dans une infobulle")
    }
}
