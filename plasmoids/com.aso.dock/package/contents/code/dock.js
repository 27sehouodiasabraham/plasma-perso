.pragma library

function hasLauncher(list, urlStr) {
    if (!list || !urlStr) return false;
    var target = String(urlStr);
    for (var i = 0; i < list.length; i++) {
        if (String(list[i]) === target) return true;
    }
    return false;
}

function toggleLauncherInList(list, urlStr) {
    var out = [];
    var target = String(urlStr);
    var found = false;
    if (list) {
        for (var i = 0; i < list.length; i++) {
            var item = String(list[i]);
            if (item === target) {
                found = true;
            } else {
                out.push(item);
            }
        }
    }
    if (!found && target.length > 0) {
        out.push(target);
    }
    return out;
}

function cleanAppLabel(display, appName) {
    if (appName && String(appName).length > 0) return String(appName);
    if (display && String(display).length > 0) return String(display);
    return "Application";
}
