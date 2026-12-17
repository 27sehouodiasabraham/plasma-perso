import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore

PlasmoidItem {
    id: root

    readonly property bool isVertical: Plasmoid.formFactor === PlasmaCore.Types.Vertical

    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation

    Layout.fillWidth: !isVertical
    Layout.fillHeight: isVertical
    Layout.minimumWidth: dockBar.implicitWidth
    Layout.minimumHeight: dockBar.implicitHeight
    implicitWidth: dockBar.implicitWidth
    implicitHeight: dockBar.implicitHeight

    DockBar {
        id: dockBar
        anchors.centerIn: parent
        isVertical: root.isVertical
        screenGeometry: Plasmoid.containment ? Plasmoid.containment.screenGeometry : Qt.rect(0, 0, 1920, 1080)
    }
}
