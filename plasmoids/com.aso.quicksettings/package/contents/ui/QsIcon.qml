import QtQuick
import org.kde.plasma.plasmoid
import org.kde.kirigami as Kirigami

// Icône qui suit le thème : la couleur est liée à Kirigami.Theme et se met à jour dès que
// le schéma de couleurs change. Réglages : « Colorer les icônes » et « Couleur des icônes ».
Kirigami.Icon {
    readonly property var cfg: Plasmoid.configuration

    property color tint: cfg.iconColorCustom ? cfg.iconColor : Kirigami.Theme.textColor
    property bool masked: cfg.tintIcons

    isMask: masked
    color: masked ? tint : "transparent"
    implicitWidth: Kirigami.Units.iconSizes.smallMedium
    implicitHeight: Kirigami.Units.iconSizes.smallMedium
    fallback: "image-missing"

    Behavior on color {
        ColorAnimation { duration: Kirigami.Units.shortDuration }
    }
}
