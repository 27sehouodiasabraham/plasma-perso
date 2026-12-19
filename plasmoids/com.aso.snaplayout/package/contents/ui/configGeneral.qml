import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

Kirigami.FormLayout {
    property alias cfg_showTwoLayouts: twoCheck.checked
    property alias cfg_showThreeLayouts: threeCheck.checked
    property alias cfg_showFourLayouts: fourCheck.checked
    property alias cfg_windowGap: gapSpin.value
    property alias cfg_outerMargin: marginSpin.value
    property alias cfg_autoCloseAfterSnap: closeCheck.checked

    Kirigami.Separator {
        Kirigami.FormData.isSection: true
        Kirigami.FormData.label: qsTr("Dispositions proposées")
    }

    QQC2.CheckBox {
        id: twoCheck
        Kirigami.FormData.label: qsTr("Afficher :")
        text: qsTr("Dispositions à 2 fenêtres (50/50 et 65/35)")
    }

    QQC2.CheckBox {
        id: threeCheck
        text: qsTr("Dispositions à 3 fenêtres (colonnes et principale + 2)")
    }

    QQC2.CheckBox {
        id: fourCheck
        text: qsTr("Disposition à 4 fenêtres (grille 2 × 2)")
    }

    Kirigami.Separator {
        Kirigami.FormData.isSection: true
        Kirigami.FormData.label: qsTr("Marges compactes")
    }

    QQC2.SpinBox {
        id: gapSpin
        Kirigami.FormData.label: qsTr("Espace entre fenêtres (px) :")
        from: 0
        to: 32
        editable: true
    }

    QQC2.SpinBox {
        id: marginSpin
        Kirigami.FormData.label: qsTr("Marge du bord d'écran (px) :")
        from: 0
        to: 32
        editable: true
    }

    QQC2.CheckBox {
        id: closeCheck
        Kirigami.FormData.label: qsTr("Comportement :")
        text: qsTr("Fermer le menu automatiquement après placement")
    }
}
