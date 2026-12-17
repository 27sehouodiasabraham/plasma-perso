import QtQuick
import org.kde.plasma.configuration

ConfigModel {
    ConfigCategory {
        name: "Général"
        icon: "configure"
        source: "configGeneral.qml"
    }
    ConfigCategory {
        name: "Comportement"
        icon: "preferences-desktop-display"
        source: "configBehavior.qml"
    }
    ConfigCategory {
        name: "Apparence"
        icon: "preferences-desktop-color"
        source: "configLook.qml"
    }
}
