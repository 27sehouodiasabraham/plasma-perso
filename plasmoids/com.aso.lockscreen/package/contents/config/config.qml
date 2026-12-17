import QtQuick
import org.kde.plasma.configuration

ConfigModel {
    ConfigCategory {
        name: "Arrière-plan"
        icon: "preferences-desktop-wallpaper"
        source: "configBackground.qml"
    }
    ConfigCategory {
        name: "Horloge et date"
        icon: "preferences-system-time"
        source: "configClock.qml"
    }
    ConfigCategory {
        name: "Profil et avatar"
        icon: "user-identity"
        source: "configProfile.qml"
    }
    ConfigCategory {
        name: "Carte et apparence"
        icon: "preferences-desktop-color"
        source: "configLook.qml"
    }
}
