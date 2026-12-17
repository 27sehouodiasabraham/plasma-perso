import QtQuick
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

// Texte des boutons avec la police et la taille choisies dans les réglages.
PlasmaComponents.Label {
    readonly property var cfg: Plasmoid.configuration
    readonly property real basePt: Kirigami.Theme.defaultFont.pointSize > 0
        ? Kirigami.Theme.defaultFont.pointSize
        : 10

    font.family: cfg && cfg.fontFamily && cfg.fontFamily.length > 0
        ? cfg.fontFamily
        : Kirigami.Theme.defaultFont.family
    font.pointSize: Math.max(5, cfg && Number(cfg.fontSize) > 0 ? Number(cfg.fontSize) : basePt)
}
