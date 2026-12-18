import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: root

    // Requis par Kicker.RootModel / RunnerModel dans Plasma 6
    readonly property var appletInterface: Plasmoid

    readonly property var cfg: Plasmoid.configuration
    readonly property bool inPanel: (Plasmoid.formFactor === PlasmaCore.Types.Horizontal
                                   || Plasmoid.formFactor === PlasmaCore.Types.Vertical)

    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: inPanel ? compactRepresentation : fullRepresentation

    Layout.minimumWidth: inPanel ? Kirigami.Units.iconSizes.medium : 560
    Layout.minimumHeight: inPanel ? Kirigami.Units.iconSizes.medium : 420
    implicitWidth: inPanel ? Kirigami.Units.iconSizes.medium : Number(cfg.popupWidth || 760)
    implicitHeight: inPanel ? Kirigami.Units.iconSizes.medium : Number(cfg.popupHeight || 560)

    Connections {
        target: Plasmoid
        function onActivated() {
            root.expanded = !root.expanded;
        }
    }

    compactRepresentation: Component {
        Item {
            implicitWidth: Kirigami.Units.iconSizes.large
            implicitHeight: Kirigami.Units.iconSizes.large

            Rectangle {
                anchors.fill: parent
                anchors.margins: 2
                radius: width / 2
                color: compactMouse.containsMouse
                    ? Qt.rgba(0.27, 0.82, 0.86, 0.22)
                    : "transparent"
                border.width: root.expanded ? 1.5 : 0
                border.color: String(root.cfg.accentColor || "#45d0db")

                Kirigami.Icon {
                    anchors.centerIn: parent
                    width: Kirigami.Units.iconSizes.medium
                    height: Kirigami.Units.iconSizes.medium
                    source: String(root.cfg.panelIcon || "view-app-grid-symbolic")
                }
            }

            MouseArea {
                id: compactMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.expanded = !root.expanded
            }
        }
    }

    fullRepresentation: Component {
        LauncherView {
            appletRef: root.appletInterface
            onRequestClose: {
                if (root.inPanel) {
                    root.expanded = false;
                }
            }
        }
    }
}
