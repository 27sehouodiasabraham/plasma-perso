import QtQuick
import org.kde.kirigami as Kirigami

// Icône qui suit le thème ou une teinte personnalisée.
Kirigami.Icon {
    property color tint: Kirigami.Theme.textColor
    property bool masked: true

    isMask: masked
    color: masked ? tint : "transparent"
    implicitWidth: Kirigami.Units.iconSizes.smallMedium
    implicitHeight: Kirigami.Units.iconSizes.smallMedium
    fallback: "image-missing"

    Behavior on color {
        ColorAnimation {
            duration: Kirigami.Units.shortDuration
        }
    }
}
