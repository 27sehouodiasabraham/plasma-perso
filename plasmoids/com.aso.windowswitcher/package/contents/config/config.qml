import QtQuick
import org.kde.plasma.configuration

ConfigModel {
    ConfigCategory {
        name: "Bouton 1"
        icon: "input-mouse"
        source: "configButton1.qml"
    }
    ConfigCategory {
        name: "Bouton 2"
        icon: "input-mouse"
        source: "configButton2.qml"
    }
    ConfigCategory {
        name: "Apparence"
        icon: "preferences-desktop-color"
        source: "configLook.qml"
    }
}
