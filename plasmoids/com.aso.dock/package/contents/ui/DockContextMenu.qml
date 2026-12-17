import QtQuick
import QtQuick.Controls as QQC2
import org.kde.plasma.plasmoid
import "../code/dock.js" as DockUtil

QQC2.Menu {
    id: menuRoot

    property var tasksModel: null
    property int targetRow: -1
    property bool isWindow: false
    property bool isMinimized: false
    property string launcherUrl: ""
    property string appTitle: ""

    readonly property bool isPinned: DockUtil.hasLauncher(Plasmoid.configuration.launchers, launcherUrl)

    function openForTask(row, windowFlag, minimizedFlag, urlStr, titleStr) {
        targetRow = row;
        isWindow = windowFlag;
        isMinimized = minimizedFlag;
        launcherUrl = urlStr || "";
        appTitle = titleStr || "Application";
        popup();
    }

    QQC2.MenuItem {
        text: qsTr("Nouvelle fenêtre")
        icon.name: "window-new"
        enabled: menuRoot.targetRow >= 0
        onTriggered: {
            if (menuRoot.tasksModel && menuRoot.targetRow >= 0) {
                menuRoot.tasksModel.requestNewInstance(menuRoot.tasksModel.makeModelIndex(menuRoot.targetRow));
            }
        }
    }

    QQC2.MenuItem {
        text: menuRoot.isPinned ? qsTr("Retirer du dock") : qsTr("Épingler au dock")
        icon.name: menuRoot.isPinned ? "window-unpin" : "pin"
        enabled: menuRoot.launcherUrl.length > 0
        onTriggered: {
            Plasmoid.configuration.launchers = DockUtil.toggleLauncherInList(
                Plasmoid.configuration.launchers,
                menuRoot.launcherUrl
            );
        }
    }

    QQC2.MenuSeparator {
        visible: menuRoot.isWindow
    }

    QQC2.MenuItem {
        visible: menuRoot.isWindow
        text: menuRoot.isMinimized ? qsTr("Restaurer") : qsTr("Minimiser")
        icon.name: menuRoot.isMinimized ? "window-restore" : "window-minimize"
        onTriggered: {
            if (menuRoot.tasksModel && menuRoot.targetRow >= 0) {
                menuRoot.tasksModel.requestToggleMinimized(menuRoot.tasksModel.makeModelIndex(menuRoot.targetRow));
            }
        }
    }

    QQC2.MenuItem {
        visible: menuRoot.isWindow
        text: qsTr("Fermer")
        icon.name: "window-close"
        onTriggered: {
            if (menuRoot.tasksModel && menuRoot.targetRow >= 0) {
                menuRoot.tasksModel.requestClose(menuRoot.tasksModel.makeModelIndex(menuRoot.targetRow));
            }
        }
    }
}
