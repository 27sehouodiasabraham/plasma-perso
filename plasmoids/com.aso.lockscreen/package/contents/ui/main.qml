import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore

PlasmoidItem {
    id: root

    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation

    Layout.minimumWidth: 420
    Layout.minimumHeight: 460
    implicitWidth: 960
    implicitHeight: 600

    fullRepresentation: Component {
        LockScreenUi {
            implicitWidth: 960
            implicitHeight: 600
        }
    }
}
