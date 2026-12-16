import QtQuick
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

// Texte des boutons avec la police et la taille choisies dans les réglages.
PlasmaComponents.Label {
    readonly property real basePt: Kirigami.Theme.defaultFont.pointSize > 0 ? Kirigami.Theme.defaultFont.pointSize : 10

    font.family: Plasmoid.configuration.fontFamily.length > 0 ? Plasmoid.configuration.fontFamily : Kirigami.Theme.defaultFont.family
    font.pointSize: Math.max(5, Plasmoid.configuration.fontSize > 0 ? Plasmoid.configuration.fontSize : basePt)
}
