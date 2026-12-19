import QtQuick
import org.kde.plasma.configuration

ConfigModel {
    ConfigCategory {
        name: qsTr("Général")
        icon: "view-grid-symbolic"
        source: "configGeneral.qml"
    }
    ConfigCategory {
        name: qsTr("Apparence")
        icon: "preferences-desktop-color"
        source: "configLook.qml"
    }
}
