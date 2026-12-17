.pragma library

var ACTION_INFO = {
    "ExposeAll":    { icon: "window-duplicate", label: "Fenêtres", tip: "Toutes les fenêtres (tous les bureaux)" },
    "Grid View":    { icon: "virtual-desktops", label: "Bureaux",  tip: "Grille des bureaux et de leurs fenêtres" },
    "Overview":     { icon: "view-grid",        label: "Aperçu",   tip: "Vue d'ensemble du bureau" },
    "Expose":       { icon: "window-duplicate", label: "Actuel",   tip: "Fenêtres du bureau actuel" },
    "ExposeClass":  { icon: "window-duplicate", label: "Appli",    tip: "Fenêtres de l'application active" },
    "Show Desktop": { icon: "user-desktop",     label: "Bureau",   tip: "Afficher le bureau" }
};

function getActionMeta(action) {
    return ACTION_INFO[action] || {
        icon: "window-duplicate",
        label: "",
        tip: ""
    };
}

function shellQuote(value) {
    return "'" + String(value).replace(/'/g, "'\\''") + "'";
}

function buildShortcutCommand(action) {
    var base = "busctl --user call org.kde.kglobalaccel /component/kwin org.kde.kglobalaccel.Component invokeShortcut ";
    var quoted = shellQuote(action);
    return base + "s " + quoted + " || " + base + "ss " + quoted + " ''";
}

function computeNextDesktopId(desktopIds, currentId, delta) {
    if (!desktopIds || desktopIds.length <= 1) {
        return currentId;
    }
    var currentIndex = -1;
    for (var i = 0; i < desktopIds.length; i++) {
        if (desktopIds[i] === currentId) {
            currentIndex = i;
            break;
        }
    }
    if (currentIndex < 0) {
        currentIndex = 0;
    }
    var step = delta > 0 ? -1 : 1;
    var nextIndex = (currentIndex + step + desktopIds.length) % desktopIds.length;
    return desktopIds[nextIndex];
}
