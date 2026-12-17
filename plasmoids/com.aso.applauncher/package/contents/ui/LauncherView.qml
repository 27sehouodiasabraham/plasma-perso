import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.private.kicker as Kicker
import org.kde.plasma.plasma5support as P5
import "../code/util.js" as Util

Item {
    id: launcherRoot

    property var appletRef: Plasmoid
    readonly property var cfg: Plasmoid.configuration

    signal requestClose()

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

    readonly property color backgroundTintColor: cfgStr("backgroundTintColor", "#050d10")
    readonly property real backgroundOpacity: Number(cfgVal("backgroundOpacity", 72)) / 100.0
    readonly property color cardBgColor: cfgStr("cardBgColor", "#586a74")
    readonly property real cardOpacity: Number(cfgVal("cardOpacity", 34)) / 100.0
    readonly property color accentColor: cfgStr("accentColor", "#45d0db")
    readonly property int cardRadius: Number(cfgVal("cardRadius", 18))

    readonly property bool showPinnedRow: Boolean(cfgVal("showPinnedRow", true))
    readonly property bool showCategoryBar: Boolean(cfgVal("showCategoryBar", true))
    readonly property bool enableCalculator: Boolean(cfgVal("enableCalculator", true))
    readonly property bool enableSystemActions: Boolean(cfgVal("enableSystemActions", true))
    readonly property bool closeOnLaunch: Boolean(cfgVal("closeOnLaunch", true))
    readonly property int gridColumns: Number(cfgVal("gridColumns", 5))
    readonly property int iconSize: Number(cfgVal("iconSize", 48))
    readonly property int maxPinnedItems: Number(cfgVal("maxPinnedItems", 8))
    readonly property string searchPlaceholder: cfgStr("searchPlaceholder", qsTr("Rechercher une application, un calcul ou une action…"))

    property int currentCategoryIndex: 0
    property int selectedGridIndex: -1
    property var inspectedItem: null

    readonly property string searchText: searchBar.text.trim()
    readonly property bool isSearchMode: searchText.length > 0

    readonly property var mathResult: enableCalculator ? Util.tryEvaluateMath(searchText) : null
    readonly property var systemActions: enableSystemActions ? Util.getMatchingSystemActions(searchText) : []

    // Modèles officiels Plasma 6 Kicker
    Kicker.RootModel {
        id: rootModel
        appletInterface: launcherRoot.appletRef
        flat: false
        showSeparators: false
        showAllApps: true
        showRecentApps: false
        showRecentDocs: false
        showPowerSession: false
        paginate: false
        onCountChanged: {
            if (launcherRoot.currentCategoryIndex >= count) {
                launcherRoot.currentCategoryIndex = 0;
            }
        }
    }

    Kicker.RunnerModel {
        id: runnerModel
        appletInterface: launcherRoot.appletRef
        favoritesModel: rootModel.favoritesModel
        query: launcherRoot.searchText
    }

    P5.DataSource {
        id: execSource
        engine: "executable"
        connectedSources: []
        onNewData: function(sourceName, data) {
            disconnectSource(sourceName);
        }
        function runCmd(cmd) {
            connectSource(cmd);
        }
    }

    readonly property var currentAppsModel: (rootModel.count > currentCategoryIndex)
        ? rootModel.modelForRow(currentCategoryIndex)
        : null

    function finishLaunch() {
        if (closeOnLaunch) {
            requestClose();
        }
    }

    function inspectModelEntry(sourceModel, rowIndex, entry) {
        if (!entry) return;
        var favId = entry.favoriteId ? String(entry.favoriteId) : "";
        var isFav = (favId.length > 0 && rootModel.favoritesModel)
            ? rootModel.favoritesModel.isFavorite(favId)
            : false;

        inspectedItem = {
            sourceModel: sourceModel,
            rowIndex: rowIndex,
            name: entry.display ? String(entry.display) : "",
            description: entry.description ? String(entry.description) : "",
            icon: entry.decoration,
            favoriteId: favId,
            isFavorite: isFav,
            actionList: entry.hasActionList ? entry.actionList : []
        };
    }

    function launchFirstSearchMatch() {
        if (systemActions.length > 0) {
            execSource.runCmd(systemActions[0].cmd);
            finishLaunch();
            return;
        }
        if (runnerModel.count > 0) {
            var firstSection = runnerModel.modelForRow(0);
            if (firstSection && firstSection.count > 0) {
                firstSection.trigger(0, "", null);
                finishLaunch();
            }
        }
    }

    Component.onCompleted: {
        searchBar.focusInput();
    }

    // Voile de fond transparent opaque
    Rectangle {
        anchors.fill: parent
        color: Qt.rgba(
            launcherRoot.backgroundTintColor.r,
            launcherRoot.backgroundTintColor.g,
            launcherRoot.backgroundTintColor.b,
            launcherRoot.backgroundOpacity
        )
    }

    // Carte centrale spatiale glassmorphique
    Rectangle {
        id: shellCard
        anchors.fill: parent
        anchors.margins: 16
        radius: launcherRoot.cardRadius
        color: Qt.rgba(
            launcherRoot.cardBgColor.r,
            launcherRoot.cardBgColor.g,
            launcherRoot.cardBgColor.b,
            launcherRoot.cardOpacity
        )
        border.width: 1
        border.color: Qt.rgba(1, 1, 1, 0.14)

        RowLayout {
            anchors.fill: parent
            anchors.margins: 20
            spacing: 16

            // Colonne principale (Recherche + Grille ou Palette)
            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 16

                SearchBar {
                    id: searchBar
                    Layout.fillWidth: true
                    placeholderText: launcherRoot.searchPlaceholder
                    accentColor: launcherRoot.accentColor
                    onAccepted: {
                        if (launcherRoot.isSearchMode) {
                            launcherRoot.launchFirstSearchMatch();
                        } else if (launcherRoot.selectedGridIndex >= 0 && launcherRoot.currentAppsModel) {
                            launcherRoot.currentAppsModel.trigger(launcherRoot.selectedGridIndex, "", null);
                            launcherRoot.finishLaunch();
                        }
                    }
                    onDownPressed: {
                        if (!launcherRoot.isSearchMode && launcherRoot.currentAppsModel && launcherRoot.currentAppsModel.count > 0) {
                            launcherRoot.selectedGridIndex = 0;
                            appGrid.forceActiveFocus();
                        }
                    }
                    onEscapePressed: launcherRoot.requestClose()
                }

                // ÉTAT 1 : GRILLE SPATIALE ÉPURÉE (avant saisie)
                ColumnLayout {
                    visible: !launcherRoot.isSearchMode
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    spacing: 14

                    PinnedRow {
                        Layout.fillWidth: true
                        visible: launcherRoot.showPinnedRow && rootModel.favoritesModel !== null && rootModel.favoritesModel.count > 0
                        favoritesModel: rootModel.favoritesModel
                        maxItems: launcherRoot.maxPinnedItems
                        accentColor: launcherRoot.accentColor
                        onItemTriggered: function(idx) {
                            rootModel.favoritesModel.trigger(idx, "", null);
                            launcherRoot.finishLaunch();
                        }
                        onItemInspected: function(idx, entry) {
                            launcherRoot.inspectModelEntry(rootModel.favoritesModel, idx, entry);
                        }
                    }

                    CategoryBar {
                        Layout.fillWidth: true
                        visible: launcherRoot.showCategoryBar && rootModel.count > 1
                        categoriesModel: rootModel
                        currentIndex: launcherRoot.currentCategoryIndex
                        accentColor: launcherRoot.accentColor
                        onCategorySelected: function(idx) {
                            launcherRoot.currentCategoryIndex = idx;
                            launcherRoot.selectedGridIndex = -1;
                        }
                    }

                    GridView {
                        id: appGrid
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        clip: true
                        cellWidth: Math.floor(width / Math.max(1, launcherRoot.gridColumns))
                        cellHeight: launcherRoot.iconSize + 48
                        model: launcherRoot.currentAppsModel

                        delegate: AppGridItem {
                            required property int index
                            required property var model

                            width: appGrid.cellWidth
                            height: appGrid.cellHeight
                            appName: model.display
                            appIcon: model.decoration
                            appDescription: model.description || ""
                            iconSize: launcherRoot.iconSize
                            accentColor: launcherRoot.accentColor
                            selected: index === launcherRoot.selectedGridIndex
                            onLaunched: {
                                if (launcherRoot.currentAppsModel) {
                                    launcherRoot.currentAppsModel.trigger(index, "", null);
                                    launcherRoot.finishLaunch();
                                }
                            }
                            onInspected: {
                                launcherRoot.selectedGridIndex = index;
                                launcherRoot.inspectModelEntry(launcherRoot.currentAppsModel, index, model);
                            }
                        }
                    }
                }

                // ÉTAT 2 : PALETTE DE COMMANDES (dès la saisie)
                Flickable {
                    visible: launcherRoot.isSearchMode
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    contentHeight: searchCol.implicitHeight
                    clip: true

                    ColumnLayout {
                        id: searchCol
                        width: parent.width
                        spacing: 10

                        // Calcul rapide instantané
                        CommandResultRow {
                            visible: launcherRoot.mathResult !== null
                            Layout.fillWidth: true
                            title: launcherRoot.mathResult ? "= " + launcherRoot.mathResult.result : ""
                            subtitle: launcherRoot.mathResult ? launcherRoot.mathResult.expression : ""
                            iconSource: "accessories-calculator"
                            badgeText: qsTr("Calcul")
                            accentColor: launcherRoot.accentColor
                            active: true
                        }

                        // Actions système correspondantes
                        Repeater {
                            model: launcherRoot.systemActions
                            delegate: CommandResultRow {
                                required property var modelData
                                Layout.fillWidth: true
                                title: modelData.title
                                subtitle: modelData.subtext
                                iconSource: modelData.icon
                                badgeText: qsTr("Système")
                                accentColor: launcherRoot.accentColor
                                onTriggered: {
                                    execSource.runCmd(modelData.cmd);
                                    launcherRoot.finishLaunch();
                                }
                            }
                        }

                        // Résultats KRunner (applications, fichiers, paramètres)
                        Repeater {
                            model: runnerModel
                            delegate: ColumnLayout {
                                id: runnerSection
                                required property int index
                                required property var model

                                readonly property var subModel: runnerModel.modelForRow(index)

                                Layout.fillWidth: true
                                spacing: 4
                                visible: subModel && subModel.count > 0

                                Text {
                                    text: model.display
                                    color: "#9db3bc"
                                    font.pixelSize: 11
                                    font.weight: Font.DemiBold
                                    Layout.topMargin: 4
                                    Layout.leftMargin: 4
                                }

                                Repeater {
                                    model: runnerSection.subModel
                                    delegate: CommandResultRow {
                                        required property int index
                                        required property var model
                                        Layout.fillWidth: true
                                        title: model.display
                                        subtitle: model.description || ""
                                        iconSource: model.decoration
                                        accentColor: launcherRoot.accentColor
                                        onTriggered: {
                                            runnerSection.subModel.trigger(index, "", null);
                                            launcherRoot.finishLaunch();
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // Panneau latéral contextuel d'actions rapides
            QuickActionsPanel {
                Layout.fillHeight: true
                Layout.preferredWidth: 232
                inspectedItem: launcherRoot.inspectedItem
                accentColor: launcherRoot.accentColor
                onLaunchRequested: {
                    if (launcherRoot.inspectedItem && launcherRoot.inspectedItem.sourceModel) {
                        launcherRoot.inspectedItem.sourceModel.trigger(launcherRoot.inspectedItem.rowIndex, "", null);
                        launcherRoot.finishLaunch();
                    }
                }
                onToggleFavoriteRequested: {
                    var item = launcherRoot.inspectedItem;
                    if (!item || !item.favoriteId || !rootModel.favoritesModel) return;
                    if (item.isFavorite) {
                        rootModel.favoritesModel.removeFavorite(item.favoriteId);
                    } else {
                        rootModel.favoritesModel.addFavorite(item.favoriteId, -1);
                    }
                    launcherRoot.inspectedItem = Object.assign({}, item, { isFavorite: !item.isFavorite });
                }
                onDesktopActionRequested: function(actionId, actionArg) {
                    if (launcherRoot.inspectedItem && launcherRoot.inspectedItem.sourceModel) {
                        launcherRoot.inspectedItem.sourceModel.trigger(launcherRoot.inspectedItem.rowIndex, actionId, actionArg);
                        launcherRoot.finishLaunch();
                    }
                }
                onClosed: {
                    launcherRoot.inspectedItem = null;
                    launcherRoot.selectedGridIndex = -1;
                }
            }
        }
    }
}
