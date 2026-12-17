import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasma5support as P5Support
import org.kde.taskmanager as TaskManager
import "../code/switcher.js" as Switcher

PlasmoidItem {
    id: root

    readonly property var cfg: Plasmoid.configuration

    function cfgBool(key, fallback) {
        return cfg && cfg[key] !== undefined && cfg[key] !== null ? Boolean(cfg[key]) : fallback;
    }

    function cfgNum(key, fallback) {
        return cfg && cfg[key] !== undefined && cfg[key] !== null ? Number(cfg[key]) : fallback;
    }

    function cfgStr(key, fallback) {
        return cfg && cfg[key] !== undefined && cfg[key] !== null ? String(cfg[key]) : fallback;
    }

    function cfgColor(key, fallback) {
        return cfg && cfg[key] !== undefined && cfg[key] !== null ? cfg[key] : fallback;
    }

    Plasmoid.backgroundHints: cfgBool("glassContainerEnabled", true)
        ? PlasmaCore.Types.NoBackground
        : PlasmaCore.Types.DefaultBackground

    preferredRepresentation: fullRepresentation
    toolTipMainText: qsTr("Fenêtres et bureaux")

    TaskManager.VirtualDesktopInfo {
        id: virtualDesktopInfo
    }

    TaskManager.ActivityInfo {
        id: activityInfo
    }

    // Compteurs de fenêtres en direct (sans lanceurs ni regroupement)
    TaskManager.TasksModel {
        id: allTasksModel
        groupMode: TaskManager.TasksModel.GroupDisabled
        filterByVirtualDesktop: false
        filterByScreen: false
        filterByActivity: true
        activity: activityInfo.currentActivity
        launcherList: []
    }

    TaskManager.TasksModel {
        id: desktopTasksModel
        groupMode: TaskManager.TasksModel.GroupDisabled
        filterByVirtualDesktop: true
        filterByScreen: false
        filterByActivity: true
        virtualDesktop: virtualDesktopInfo.currentDesktop
        activity: activityInfo.currentActivity
        launcherList: []
    }

    function windowCountForAction(action, isCustom) {
        if (isCustom || !cfgBool("showWindowCount", true)) {
            return 0;
        }
        if (action === "ExposeAll" || action === "Overview") {
            return allTasksModel.count;
        }
        if (action === "Expose") {
            return desktopTasksModel.count;
        }
        return 0;
    }

    function buttonInfo(n) {
        var prefix = n === 1 ? "b1" : "b2";
        var kind = cfgNum(prefix + "Kind", 0);
        var action = cfgStr(prefix + "Action", n === 1 ? "ExposeAll" : "Grid View");
        var info = Switcher.getActionMeta(action);
        var custom = kind === 1;
        var icon = cfgStr(prefix + "Icon", "");
        var tip = cfgStr(prefix + "Tooltip", "");
        var label = cfgStr(prefix + "Label", "");
        var command = cfgStr(prefix + "Command", "");

        var count = windowCountForAction(action, custom);
        var autoTip = custom ? command : info.tip;
        if (!custom && count > 0 && tip.length === 0) {
            autoTip = info.tip + " (" + count + ")";
        }

        return {
            enabled: cfgBool(prefix + "Enabled", true),
            custom: custom,
            action: action,
            command: command,
            icon: icon.length > 0 ? icon : (custom ? "system-run" : info.icon),
            tip: tip.length > 0 ? tip : autoTip,
            label: label.length > 0 ? label : (custom ? "" : info.label),
            colorCustom: cfgBool(prefix + "IconColorCustom", false),
            color: cfgColor(prefix + "IconColor", "#e8f4f8"),
            badgeCount: count,
            showBadge: count > 0
        };
    }

    property int _seq: 0

    P5Support.DataSource {
        id: exec
        engine: "executable"
        connectedSources: []
        onNewData: function (source, data) {
            disconnectSource(source);
        }
    }

    function trigger(info) {
        var cmd;
        if (info.custom) {
            if (!info.command || info.command.length === 0) {
                return;
            }
            cmd = info.command;
        } else {
            cmd = Switcher.buildShortcutCommand(info.action);
        }
        exec.connectSource(cmd + "\n# " + (++_seq));
    }

    function triggerOverview() {
        if (!cfgBool("middleClickOverview", true)) {
            return;
        }
        exec.connectSource(Switcher.buildShortcutCommand("Overview") + "\n# " + (++_seq));
    }

    fullRepresentation: Item {
        id: container

        readonly property bool vertical: root.cfgNum("orientation", 0) === 0
            ? Plasmoid.formFactor === PlasmaCore.Types.Vertical
            : root.cfgNum("orientation", 0) === 2
        readonly property int thickness: Math.round(vertical ? root.width : root.height)
        readonly property int autoIcon: Math.max(16, Math.min(48, Math.round(thickness * 0.55)))
        readonly property bool glassEnabled: root.cfgBool("glassContainerEnabled", true)
        readonly property int pad: glassEnabled ? root.cfgNum("pillPadding", 5) : 0
        readonly property color accent: root.cfgColor("accentColor", "#45d0db")
        readonly property color bgColor: root.cfgColor("glassBgColor", "#0b161c")
        readonly property real bgOpacity: root.cfgNum("glassOpacity", 72) / 100.0

        readonly property var first: root.buttonInfo(root.cfgBool("swapOrder", false) ? 2 : 1)
        readonly property var second: root.buttonInfo(root.cfgBool("swapOrder", false) ? 1 : 2)

        implicitWidth: islandFrame.implicitWidth
        implicitHeight: islandFrame.implicitHeight
        Layout.minimumWidth: implicitWidth
        Layout.minimumHeight: implicitHeight
        opacity: root.cfgNum("widgetOpacity", 100) / 100.0

        Rectangle {
            id: islandFrame
            anchors.centerIn: parent
            implicitWidth: row.implicitWidth + container.pad * 2
            implicitHeight: row.implicitHeight + container.pad * 2
            radius: container.glassEnabled ? root.cfgNum("pillRadius", 16) : 0
            color: container.glassEnabled
                ? Qt.rgba(container.bgColor.r, container.bgColor.g, container.bgColor.b, container.bgOpacity)
                : "transparent"
            border.width: (container.glassEnabled && root.cfgBool("showBorder", true)) ? 1 : 0
            border.color: Qt.rgba(1, 1, 1, 0.16)

            WheelHandler {
                enabled: root.cfgBool("wheelSwitchDesktop", true)
                acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                onWheel: function(event) {
                    var delta = event.angleDelta.y !== 0 ? event.angleDelta.y : event.angleDelta.x;
                    if (Math.abs(delta) < 15) {
                        return;
                    }
                    var nextId = Switcher.computeNextDesktopId(
                        virtualDesktopInfo.desktopIds,
                        virtualDesktopInfo.currentDesktop,
                        delta
                    );
                    if (nextId !== virtualDesktopInfo.currentDesktop) {
                        virtualDesktopInfo.currentDesktop = nextId;
                    }
                }
            }

            GridLayout {
                id: row
                anchors.centerIn: parent
                flow: container.vertical ? GridLayout.TopToBottom : GridLayout.LeftToRight
                rowSpacing: root.cfgNum("buttonSpacing", 6)
                columnSpacing: root.cfgNum("buttonSpacing", 6)

                PanelButton {
                    visible: container.first.enabled
                    vertical: container.vertical
                    autoIconSize: container.autoIcon
                    iconName: container.first.icon
                    label: container.first.label
                    tip: container.first.tip
                    iconColorCustom: container.first.colorCustom
                    iconColor: container.first.color
                    accentColor: container.accent
                    badgeCount: container.first.badgeCount
                    showBadge: container.first.showBadge
                    onActivated: root.trigger(container.first)
                    onMiddleClicked: root.triggerOverview()
                }

                PanelButton {
                    visible: container.second.enabled
                    vertical: container.vertical
                    autoIconSize: container.autoIcon
                    iconName: container.second.icon
                    label: container.second.label
                    tip: container.second.tip
                    iconColorCustom: container.second.colorCustom
                    iconColor: container.second.color
                    accentColor: container.accent
                    badgeCount: container.second.badgeCount
                    showBadge: container.second.showBadge
                    onActivated: root.trigger(container.second)
                    onMiddleClicked: root.triggerOverview()
                }

                // Séparateur discret avant les pilules de bureaux virtuels
                Rectangle {
                    visible: root.cfgBool("showDesktopPills", true)
                        && virtualDesktopInfo.desktopIds
                        && virtualDesktopInfo.desktopIds.length > 1
                        && (container.first.enabled || container.second.enabled)
                    Layout.alignment: Qt.AlignCenter
                    implicitWidth: container.vertical ? 16 : 1
                    implicitHeight: container.vertical ? 1 : 16
                    color: Qt.rgba(1, 1, 1, 0.14)
                }

                DesktopPills {
                    visible: root.cfgBool("showDesktopPills", true)
                        && virtualDesktopInfo.desktopIds
                        && virtualDesktopInfo.desktopIds.length > 1
                    desktopInfo: virtualDesktopInfo
                    vertical: container.vertical
                    accentColor: container.accent
                    showTooltips: root.cfgBool("showTooltips", true)
                }
            }
        }
    }
}
