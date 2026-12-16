import QtQuick
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

// Texte avec la police choisie dans les réglages.
// custom = true : applique aussi la taille personnalisée (texte de la barre).
PlasmaComponents.Label {
    property bool small: false
    property bool custom: false
    property real sizeScale: 1

    readonly property real basePt: Kirigami.Theme.defaultFont.pointSize > 0 ? Kirigami.Theme.defaultFont.pointSize : 10

    font.family: Plasmoid.configuration.fontFamily.length > 0 ? Plasmoid.configuration.fontFamily : Kirigami.Theme.defaultFont.family
    font.pointSize: Math.max(5, ((custom && Plasmoid.configuration.fontSize > 0) ? Plasmoid.configuration.fontSize : basePt)
                             * (small ? 0.85 : 1) * sizeScale)
}
