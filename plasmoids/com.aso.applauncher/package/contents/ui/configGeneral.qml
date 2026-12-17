import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

Kirigami.FormLayout {
    property alias cfg_panelIcon: panelIconField.text
    property alias cfg_searchPlaceholder: placeholderField.text
    property alias cfg_showPinnedRow: pinnedCheck.checked
    property alias cfg_enableCalculator: calcCheck.checked
    property alias cfg_enableSystemActions: systemCheck.checked
    property alias cfg_closeOnLaunch: closeCheck.checked

    Kirigami.Separator {
        Kirigami.FormData.isSection: true
        Kirigami.FormData.label: qsTr("Comportement du lanceur")
    }

    QQC2.TextField {
        id: panelIconField
        Kirigami.FormData.label: qsTr("Icône du panneau :")
        placeholderText: "view-app-grid-symbolic"
    }

    QQC2.TextField {
        id: placeholderField
        Kirigami.FormData.label: qsTr("Texte de recherche :")
        placeholderText: qsTr("Rechercher une application, un calcul ou une action…")
    }

    QQC2.CheckBox {
        id: pinnedCheck
        Kirigami.FormData.label: qsTr("Essentiels :")
        text: qsTr("Afficher la rangée d'applications épinglées")
    }

    QQC2.CheckBox {
        id: calcCheck
        Kirigami.FormData.label: qsTr("Palette :")
        text: qsTr("Activer la calculatrice instantanée dans la recherche")
    }

    QQC2.CheckBox {
        id: systemCheck
        text: qsTr("Inclure les actions système (Verrouiller, Veille, Éteindre)")
    }

    QQC2.CheckBox {
        id: closeCheck
        Kirigami.FormData.label: qsTr("Lancement :")
        text: qsTr("Fermer le lanceur automatiquement après ouverture")
    }
}
