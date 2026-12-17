// Layout de bureau ASO Floating Glass (Plasma 6)
// Principe : appels API Plasma vers les widgets autonomes (com.aso.*).
// Aucun code de widget n'est dupliqué ici : toute mise à jour d'un dossier
// dans plasmoids/ s'active directement sur le bureau.

var plasma = getApiVersion(1);

function hasWidget(widgetId) {
    return typeof knownWidgetTypes !== "undefined" && knownWidgetTypes.indexOf(widgetId) >= 0;
}

function addAutonomousWidget(container, primaryId, fallbackId) {
    if (hasWidget(primaryId)) {
        return container.addWidget(primaryId);
    }
    if (fallbackId && hasWidget(fallbackId)) {
        return container.addWidget(fallbackId);
    }
    return null;
}

// 1. Fond d'écran par défaut (installé depuis package/contents/wallpapers/)
var dataRoot = userDataPath();
if (dataRoot.length > 0 && dataRoot.charAt(dataRoot.length - 1) !== "/") {
    dataRoot += "/";
}
var defaultWallpaper = dataRoot + "wallpapers/aso-desktop/01-aurora-teal.jpg";

var allDesktops = desktopsForActivity(currentActivity());
for (var i = 0; i < allDesktops.length; i++) {
    var desktop = allDesktops[i];
    desktop.wallpaperPlugin = "org.kde.image";
    desktop.currentConfigGroup = ["Wallpaper", "org.kde.image", "General"];
    desktop.writeConfig("Image", defaultWallpaper);
    desktop.writeConfig("FillMode", 2);
}

// 2. Îlot haut gauche : Lanceur d'applications + Switcher fenêtres/bureaux
var topLeft = new plasma.Panel();
topLeft.location = "top";
topLeft.alignment = "left";
topLeft.floating = true;
topLeft.lengthMode = "fit";
topLeft.height = 46;
topLeft.hiding = "none";

addAutonomousWidget(topLeft, "com.aso.applauncher", "org.kde.plasma.kickoff");
addAutonomousWidget(topLeft, "com.aso.windowswitcher", null);

// 3. Îlot haut centre : Date, heure & notifications
var topCenter = new plasma.Panel();
topCenter.location = "top";
topCenter.alignment = "center";
topCenter.floating = true;
topCenter.lengthMode = "fit";
topCenter.height = 46;
topCenter.hiding = "none";

addAutonomousWidget(topCenter, "com.aso.datetime", "org.kde.plasma.digitalclock");

// 4. Îlot haut droit : Réglages rapides
var topRight = new plasma.Panel();
topRight.location = "top";
topRight.alignment = "right";
topRight.floating = true;
topRight.lengthMode = "fit";
topRight.height = 46;
topRight.hiding = "none";

addAutonomousWidget(topRight, "com.aso.quicksettings", "org.kde.plasma.systemtray");

// 5. Îlot bas centre : Dock flottant des applications
var bottomDock = new plasma.Panel();
bottomDock.location = "bottom";
bottomDock.alignment = "center";
bottomDock.floating = true;
bottomDock.lengthMode = "fit";
bottomDock.height = 66;
bottomDock.hiding = "dodgewindows";

addAutonomousWidget(bottomDock, "com.aso.dock", "org.kde.plasma.icontasks");
