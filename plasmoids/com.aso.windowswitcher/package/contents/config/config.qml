import QtQuick
import org.kde.plasma.configuration

ConfigModel {
    ConfigCategory {
        name: qsTr("Bouton 1")
        icon: "input-mouse"
        source: "configButton1.qml"
    }
    ConfigCategory {
        name: qsTr("Bouton 2")
        icon: "input-mouse"
        source: "configButton2.qml"
    }
    ConfigCategory {
        name: qsTr("Bureaux & Fenêtres")
        icon: "virtual-desktops"
        source: "configBehavior.qml"
    }
    ConfigCategory {
        name: qsTr("Apparence")
        icon: "preferences-desktop-color"
        source: "configLook.qml"
    }
}
