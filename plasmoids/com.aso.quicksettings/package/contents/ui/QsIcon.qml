import QtQuick
import org.kde.kirigami as Kirigami

// Icône monochrome qui suit automatiquement le thème (clair/sombre) :
// la couleur est liée à Kirigami.Theme et se met à jour dès que le schéma de couleurs change.
Kirigami.Icon {
    property color tint: Kirigami.Theme.textColor

    isMask: true
    color: tint
    implicitWidth: Kirigami.Units.iconSizes.smallMedium
    implicitHeight: Kirigami.Units.iconSizes.smallMedium
    fallback: "image-missing"

    Behavior on color {
        ColorAnimation { duration: Kirigami.Units.shortDuration }
    }
}
