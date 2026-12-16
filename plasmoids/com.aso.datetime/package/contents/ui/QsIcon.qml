import QtQuick
import org.kde.kirigami as Kirigami

// Icône qui suit le thème : couleur liée à Kirigami.Theme (mise à jour dès que le schéma de couleurs change).
// masked = false : conserve les couleurs d'origine de l'icône.
Kirigami.Icon {
    property color tint: Kirigami.Theme.textColor
    property bool masked: true

    isMask: masked
    color: masked ? tint : "transparent"
    implicitWidth: Kirigami.Units.iconSizes.smallMedium
    implicitHeight: Kirigami.Units.iconSizes.smallMedium
    fallback: "image-missing"

    Behavior on color {
        ColorAnimation { duration: Kirigami.Units.shortDuration }
    }
}
