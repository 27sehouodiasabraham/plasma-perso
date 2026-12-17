import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.taskmanager as TaskManager

Item {
    id: dockBar

    property bool isVertical: false
    property rect screenGeometry: Qt.rect(0, 0, 1920, 1080)

    readonly property var cfg: Plasmoid.configuration

    function cfgStr(key, fallback) {
        if (cfg && cfg[key] !== undefined && cfg[key] !== null && String(cfg[key]).length > 0) {
            return String(cfg[key]);
        }
        return fallback;
    }

    function cfgVal(key, fallback) {
        if (cfg && cfg[key] !== undefined && cfg[key] !== null) {
            return cfg[key];
        }
        return fallback;
    }

    readonly property int iconSize: Number(cfgVal("iconSize", 42))
    readonly property int itemSpacing: Number(cfgVal("itemSpacing", 8))
    readonly property int dockPadding: Number(cfgVal("dockPadding", 10))
    readonly property int dockRadius: Number(cfgVal("dockRadius", 18))
    readonly property color dockBgColor: cfgStr("dockBgColor", "#0b161c")
    readonly property real dockOpacity: Number(cfgVal("dockOpacity", 72)) / 100.0
    readonly property color accentColor: cfgStr("accentColor", "#45d0db")
    readonly property bool showBorder: Boolean(cfgVal("showBorder", true))
    readonly property bool hoverZoomEnabled: Boolean(cfgVal("hoverZoomEnabled", true))
    readonly property bool showTooltips: Boolean(cfgVal("showTooltips", true))
    readonly property bool minimizeOnActiveClick: Boolean(cfgVal("minimizeOnActiveClick", true))
    readonly property int middleClickAction: Number(cfgVal("middleClickAction", 0))

    implicitWidth: Math.max(iconSize + dockPadding * 2, pillBg.implicitWidth)
    implicitHeight: Math.max(iconSize + dockPadding * 2, pillBg.implicitHeight)

    TaskManager.VirtualDesktopInfo {
        id: virtualDesktopInfo
    }

    TaskManager.ActivityInfo {
        id: activityInfo
    }

    TaskManager.TasksModel {
        id: tasksModel
        sortMode: TaskManager.TasksModel.SortManual
        groupMode: Boolean(dockBar.cfgVal("groupApplications", true))
            ? TaskManager.TasksModel.GroupApplications
            : TaskManager.TasksModel.GroupDisabled
        separateLaunchers: Boolean(dockBar.cfgVal("separateLaunchers", false))
        filterByVirtualDesktop: Boolean(dockBar.cfgVal("filterByCurrentDesktop", false))
        filterByScreen: Boolean(dockBar.cfgVal("filterByCurrentScreen", false))
        filterByActivity: true
        virtualDesktop: virtualDesktopInfo.currentDesktop
        activity: activityInfo.currentActivity
        screenGeometry: dockBar.screenGeometry
        launcherList: dockBar.cfg && dockBar.cfg.launchers ? dockBar.cfg.launchers : []
    }

    function handlePrimaryClick(row, entry) {
        var idx = tasksModel.makeModelIndex(row);
        if (entry.IsGroupParent === true && Number(entry.ChildCount || 0) > 1) {
            groupPopup.parentRow = row;
            groupPopup.childCount = Number(entry.ChildCount || 0);
            groupPopup.x = Math.round((dockBar.width - 250) / 2);
            groupPopup.y = -groupPopup.height - 10;
            groupPopup.open();
            return;
        }
        if (entry.IsLauncher === true) {
            tasksModel.requestActivate(idx);
            return;
        }
        if (entry.IsActive === true && dockBar.minimizeOnActiveClick) {
            tasksModel.requestToggleMinimized(idx);
        } else {
            tasksModel.requestActivate(idx);
        }
    }

    function handleMiddleClick(row) {
        var idx = tasksModel.makeModelIndex(row);
        if (dockBar.middleClickAction === 1) {
            tasksModel.requestClose(idx);
        } else if (dockBar.middleClickAction === 2) {
            tasksModel.requestToggleMinimized(idx);
        } else {
            tasksModel.requestNewInstance(idx);
        }
    }

    // Îlot vitré flottant
    Rectangle {
        id: pillBg
        anchors.centerIn: parent
        implicitWidth: itemsLayout.implicitWidth + dockBar.dockPadding * 2
        implicitHeight: itemsLayout.implicitHeight + dockBar.dockPadding * 2
        radius: dockBar.dockRadius
        color: Qt.rgba(
            dockBar.dockBgColor.r,
            dockBar.dockBgColor.g,
            dockBar.dockBgColor.b,
            dockBar.dockOpacity
        )
        border.width: dockBar.showBorder ? 1 : 0
        border.color: Qt.rgba(1, 1, 1, 0.16)

        GridLayout {
            id: itemsLayout
            anchors.centerIn: parent
            flow: dockBar.isVertical ? GridLayout.TopToBottom : GridLayout.LeftToRight
            columnSpacing: dockBar.itemSpacing
            rowSpacing: dockBar.itemSpacing

            Repeater {
                model: tasksModel

                delegate: DockItem {
                    required property int index
                    required property var model

                    rowIndex: index
                    taskModel: model
                    tasksBackend: tasksModel
                    iconSize: dockBar.iconSize
                    accentColor: dockBar.accentColor
                    hoverZoomEnabled: dockBar.hoverZoomEnabled
                    showTooltips: dockBar.showTooltips
                    isVertical: dockBar.isVertical

                    onPrimaryClicked: dockBar.handlePrimaryClick(index, model)
                    onMiddleClicked: dockBar.handleMiddleClick(index)
                    onContextRequested: {
                        contextMenu.openForTask(
                            index,
                            model.IsWindow === true,
                            model.IsMinimized === true,
                            model.LauncherUrlWithoutIcon ? String(model.LauncherUrlWithoutIcon) : "",
                            model.AppName ? String(model.AppName) : String(model.display || "")
                        );
                    }
                }
            }
        }
    }

    DockContextMenu {
        id: contextMenu
        tasksModel: tasksModel
    }

    GroupWindowPopup {
        id: groupPopup
        tasksModel: tasksModel
        accentColor: dockBar.accentColor
    }
}
