import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

Kirigami.FormLayout {
    property alias cfg_showWindowCount: countCheck.checked
    property alias cfg_showDesktopPills: pillsCheck.checked
    property alias cfg_wheelSwitchDesktop: wheelCheck.checked
    property alias cfg_middleClickOverview: middleCheck.checked

    Kirigami.Separator {
        Kirigami.FormData.isSection: true
        Kirigami.FormData.label: qsTr("Indicateurs en direct")
    }

    QQC2.CheckBox {
        id: countCheck
        Kirigami.FormData.label: qsTr("Fenêtres :")
        text: qsTr("Afficher la pastille du nombre de fenêtres ouvertes")
    }

    QQC2.CheckBox {
        id: pillsCheck
        Kirigami.FormData.label: qsTr("Bureaux virtuels :")
        text: qsTr("Afficher les pilules interactives des bureaux (si > 1 bureau)")
    }

    Kirigami.Separator {
        Kirigami.FormData.isSection: true
        Kirigami.FormData.label: qsTr("Navigation rapide")
    }

    QQC2.CheckBox {
        id: wheelCheck
        Kirigami.FormData.label: qsTr("Molette :")
        text: qsTr("Basculer entre les bureaux virtuels avec la molette")
    }

    QQC2.CheckBox {
        id: middleCheck
        Kirigami.FormData.label: qsTr("Clic du milieu :")
        text: qsTr("Ouvrir la Vue d'ensemble KWin (Overview)")
    }
}
