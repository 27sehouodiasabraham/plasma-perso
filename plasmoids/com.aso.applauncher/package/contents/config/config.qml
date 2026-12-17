import QtQuick
import org.kde.plasma.configuration

ConfigModel {
    ConfigCategory {
        name: "Général"
        icon: "configure"
        source: "configGeneral.qml"
    }
    ConfigCategory {
        name: "Catégories et grille"
        icon: "view-grid"
        source: "configCategories.qml"
    }
    ConfigCategory {
        name: "Apparence"
        icon: "preferences-desktop-color"
        source: "configLook.qml"
    }
}
