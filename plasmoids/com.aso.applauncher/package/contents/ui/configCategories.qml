import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

Kirigami.FormLayout {
    property alias cfg_showCategoryBar: catBarCheck.checked
    property alias cfg_gridColumns: colsSpin.value
    property alias cfg_iconSize: iconSizeSpin.value
    property alias cfg_maxPinnedItems: maxPinnedSpin.value

    Kirigami.Separator {
        Kirigami.FormData.isSection: true
        Kirigami.FormData.label: qsTr("Catégories et disposition")
    }

    QQC2.CheckBox {
        id: catBarCheck
        Kirigami.FormData.label: qsTr("Filtres :")
        text: qsTr("Afficher les filtres de catégories rapides")
    }

    QQC2.SpinBox {
        id: colsSpin
        Kirigami.FormData.label: qsTr("Colonnes dans la grille :")
        from: 3
        to: 8
    }

    QQC2.SpinBox {
        id: iconSizeSpin
        Kirigami.FormData.label: qsTr("Taille des icônes (px) :")
        from: 32
        to: 72
    }

    QQC2.SpinBox {
        id: maxPinnedSpin
        Kirigami.FormData.label: qsTr("Nombre max d'essentiels :")
        from: 4
        to: 12
    }
}
