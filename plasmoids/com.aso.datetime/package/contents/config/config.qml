import QtQuick
import org.kde.plasma.configuration

ConfigModel {
    ConfigCategory {
        name: "Heure et date"
        icon: "preferences-system-time"
        source: "configTime.qml"
    }
    ConfigCategory {
        name: "Texte"
        icon: "preferences-desktop-font"
        source: "configText.qml"
    }
    ConfigCategory {
        name: "Cloche"
        icon: "notifications"
        source: "configBell.qml"
    }
    ConfigCategory {
        name: "Fond et opacité"
        icon: "preferences-desktop-color"
        source: "configBackground.qml"
    }
    ConfigCategory {
        name: "Fenêtre"
        icon: "window"
        source: "configPopup.qml"
    }
    ConfigCategory {
        name: "Notifications"
        icon: "preferences-system-notifications"
        source: "configNotifs.qml"
    }
    ConfigCategory {
        name: "Calendrier"
        icon: "view-calendar"
        source: "configCalendar.qml"
    }
}
