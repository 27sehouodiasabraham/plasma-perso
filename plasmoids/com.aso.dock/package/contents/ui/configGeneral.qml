import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

Kirigami.FormLayout {
    property alias cfg_filterByCurrentScreen: screenCheck.checked
    property alias cfg_filterByCurrentDesktop: desktopCheck.checked
    property alias cfg_groupApplications: groupCheck.checked
    property alias cfg_separateLaunchers: separateCheck.checked

    Kirigami.Separator {
        Kirigami.FormData.isSection: true
        Kirigami.FormData.label: qsTr("Filtrage des fenêtres")
    }

    QQC2.CheckBox {
        id: screenCheck
        Kirigami.FormData.label: qsTr("Affichage :")
        text: qsTr("Afficher uniquement les fenêtres de l'écran actuel")
    }

    QQC2.CheckBox {
        id: desktopCheck
        text: qsTr("Afficher uniquement les fenêtres du bureau virtuel actuel")
    }

    Kirigami.Separator {
        Kirigami.FormData.isSection: true
        Kirigami.FormData.label: qsTr("Organisation")
    }

    QQC2.CheckBox {
        id: groupCheck
        Kirigami.FormData.label: qsTr("Groupement :")
        text: qsTr("Regrouper plusieurs fenêtres d'une même application")
    }

    QQC2.CheckBox {
        id: separateCheck
        text: qsTr("Séparer les lanceurs épinglés des fenêtres ouvertes")
    }
}
