import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasma5support as P5Support
import org.kde.kirigami as Kirigami
import "../code/layouts.js" as Layouts

PlasmoidItem {
    id: root

    readonly property var cfg: Plasmoid.configuration
    readonly property bool inPanel: (Plasmoid.formFactor === PlasmaCore.Types.Horizontal
                                   || Plasmoid.formFactor === PlasmaCore.Types.Vertical)

    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: inPanel ? compactRepresentation : fullRepresentation
    toolTipMainText: qsTr("Snap")
    toolTipSubText: qsTr("2 – 4 zones")

    property int _seq: 0

    function scriptPath() {
        var url = String(Qt.resolvedUrl("../scripts/snap-exec.sh"));
        return url.replace(/^file:\/\//, "");
    }

    P5Support.DataSource {
        id: exec
        engine: "executable"
        connectedSources: []
        onNewData: function (source, data) {
            disconnectSource(source);
        }
    }

    function runSnapSingle(layoutData, zoneIndex) {
        var zones = Layouts.encodeZonesParam(layoutData.zones);
        var gap = cfg && cfg.windowGap !== undefined ? Number(cfg.windowGap) : 6;
        var margin = cfg && cfg.outerMargin !== undefined ? Number(cfg.outerMargin) : 6;
        var cmd = "bash " + Layouts.shellQuote(scriptPath())
            + " single " + Layouts.shellQuote(zones)
            + " " + Number(zoneIndex)
            + " " + gap
            + " " + margin;
        exec.connectSource(cmd + "\n# " + (++_seq));
        if (root.inPanel && (!cfg || cfg.autoCloseAfterSnap !== false)) {
            root.expanded = false;
        }
    }

    function runSnapAuto(layoutData) {
        var zones = Layouts.encodeZonesParam(layoutData.zones);
        var gap = cfg && cfg.windowGap !== undefined ? Number(cfg.windowGap) : 6;
        var margin = cfg && cfg.outerMargin !== undefined ? Number(cfg.outerMargin) : 6;
        var cmd = "bash " + Layouts.shellQuote(scriptPath())
            + " auto " + Layouts.shellQuote(zones)
            + " " + gap
            + " " + margin;
        exec.connectSource(cmd + "\n# " + (++_seq));
        if (root.inPanel && (!cfg || cfg.autoCloseAfterSnap !== false)) {
            root.expanded = false;
        }
    }

    function runApplyWindowStyle() {
        var cmd = "bash " + Layouts.shellQuote(scriptPath()) + " style";
        exec.connectSource(cmd + "\n# " + (++_seq));
        if (root.inPanel) {
            root.expanded = false;
        }
    }

    Connections {
        target: Plasmoid
        function onActivated() {
            root.expanded = !root.expanded;
        }
    }

    compactRepresentation: MouseArea {
        id: compact

        readonly property bool vertical: Plasmoid.formFactor === PlasmaCore.Types.Vertical
        readonly property color accent: root.cfg && root.cfg.accentColor ? root.cfg.accentColor : "#45d0db"

        Layout.minimumWidth: 34
        Layout.minimumHeight: 34
        Layout.preferredWidth: 36
        Layout.preferredHeight: 36
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.expanded = !root.expanded

        Rectangle {
            anchors.centerIn: parent
            width: Math.min(parent.width, parent.height) - 2
            height: width
            radius: 10
            color: root.expanded
                ? Qt.alpha(compact.accent, 0.24)
                : (compact.containsMouse ? Qt.rgba(1, 1, 1, 0.12) : "transparent")
            border.width: (root.expanded || compact.containsMouse) ? 1 : 0
            border.color: Qt.alpha(compact.accent, 0.55)

            Kirigami.Icon {
                anchors.centerIn: parent
                width: 18
                height: 18
                isMask: true
                color: (root.expanded || compact.containsMouse) ? compact.accent : "#e8f4f8"
                source: root.cfg && root.cfg.panelIcon ? String(root.cfg.panelIcon) : "view-grid-symbolic"
            }
        }
    }

    fullRepresentation: Component {
        Item {
            id: full
            clip: true

            readonly property real maxW: Math.max(300, (Screen.desktopAvailableWidth > 0 ? Screen.desktopAvailableWidth : 1280) - Kirigami.Units.gridUnit * 2)
            readonly property real maxH: Math.max(240, (Screen.desktopAvailableHeight > 0 ? Screen.desktopAvailableHeight : 720) - Kirigami.Units.gridUnit * 5)

            implicitWidth: Math.min(maxW, popupContent.implicitWidth)
            implicitHeight: Math.min(maxH, popupContent.implicitHeight)
            Layout.preferredWidth: implicitWidth
            Layout.preferredHeight: implicitHeight
            Layout.maximumWidth: maxW
            Layout.maximumHeight: maxH

            SnapPopup {
                id: popupContent
                anchors.fill: parent
                onSnapSingleRequested: function(layoutData, zoneIndex) {
                    root.runSnapSingle(layoutData, zoneIndex);
                }
                onSnapAutoRequested: function(layoutData) {
                    root.runSnapAuto(layoutData);
                }
                onApplyWindowStyleRequested: {
                    root.runApplyWindowStyle();
                }
            }
        }
    }
}
