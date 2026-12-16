import QtQuick
import org.kde.plasma.configuration

ConfigModel {
    ConfigCategory {
        name: "Barre du panneau"
        icon: "view-list-icons"
        source: "configBar.qml"
    }
    ConfigCategory {
        name: "Fonctionnalités"
        icon: "configure-toolbars"
        source: "configFeatures.qml"
    }
    ConfigCategory {
        name: "Icônes"
        icon: "preferences-desktop-icons"
        source: "configIcons.qml"
    }
    ConfigCategory {
        name: "Apparence"
        icon: "preferences-desktop-color"
        source: "configLook.qml"
    }
    ConfigCategory {
        name: "Comportement"
        icon: "configure"
        source: "configBehavior.qml"
    }
}
