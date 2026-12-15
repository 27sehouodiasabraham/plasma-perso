.pragma library

// Quote une chaîne pour l'insérer dans une commande shell (sh -c).
function shq(s) {
    return "'" + String(s).replace(/'/g, "'\\''") + "'";
}

// Découpe une ligne "terse" de nmcli (séparateur ':' ; ':' et '\' échappés par '\').
function splitTerse(line) {
    var out = [], cur = "";
    for (var i = 0; i < line.length; i++) {
        var c = line[i];
        if (c === "\\" && i + 1 < line.length) {
            cur += line[++i];
        } else if (c === ":") {
            out.push(cur);
            cur = "";
        } else {
            cur += c;
        }
    }
    out.push(cur);
    return out;
}

function unescapeTerse(s) {
    return String(s).replace(/\\(.)/g, "$1");
}

// Parse des lignes "clé=valeur" (la valeur peut contenir '=').
function parseKeyValues(text) {
    var kv = {};
    text.split("\n").forEach(function (l) {
        var i = l.indexOf("=");
        if (i > 0) kv[l.slice(0, i)] = l.slice(i + 1).trim();
    });
    return kv;
}

// Synchronise un ListModel avec un tableau SANS le recréer (évite de perdre
// la position de défilement et le champ mot de passe lors des rafraîchissements).
function syncModel(model, arr, key) {
    var want = {}, i;
    arr.forEach(function (o) { want[o[key]] = o; });
    for (i = model.count - 1; i >= 0; i--) {
        if (!want[model.get(i)[key]]) model.remove(i);
    }
    var have = {};
    for (i = 0; i < model.count; i++) {
        var k = model.get(i)[key];
        have[k] = true;
        model.set(i, want[k]);
    }
    arr.forEach(function (o) {
        if (!have[o[key]]) model.append(o);
    });
}

// ---- Niveaux de signal (0 à 4 barres) ----
function wifiLevel(pct) {
    if (pct >= 75) return 4;
    if (pct >= 50) return 3;
    if (pct >= 25) return 2;
    if (pct > 0) return 1;
    return 0;
}

function rssiLevel(dbm) {
    if (dbm >= -55) return 4;
    if (dbm >= -67) return 3;
    if (dbm >= -80) return 2;
    return 1;
}

// ---- Noms d'icônes (vérifiés dans breeze-icons) ----
function batteryIcon(level, charging, present) {
    if (!present) return "battery-missing";
    var step = Math.max(0, Math.min(100, Math.round(level / 10) * 10));
    var n = ("000" + step).slice(-3);
    return "battery-" + n + (charging ? "-charging" : "");
}

function volumeIcon(vol, muted) {
    if (muted || vol <= 0) return "audio-volume-muted";
    if (vol < 34) return "audio-volume-low";
    if (vol < 67) return "audio-volume-medium";
    return "audio-volume-high";
}

function wifiIcon(enabled, connected, pct) {
    if (!enabled) return "network-wireless-off";
    if (!connected) return "network-wireless-disconnected";
    if (pct >= 75) return "network-wireless-signal-excellent";
    if (pct >= 50) return "network-wireless-signal-good";
    if (pct >= 25) return "network-wireless-signal-ok";
    if (pct > 0) return "network-wireless-signal-weak";
    return "network-wireless-signal-none";
}

function profileIcon(p) {
    if (p === "performance") return "battery-profile-performance";
    if (p === "power-saver") return "battery-profile-powersave";
    return "battery-profile-balanced";
}

function profileLabel(p) {
    if (p === "performance") return "Performance";
    if (p === "power-saver") return "Économie d'énergie";
    if (p === "balanced") return "Équilibré";
    return p || "Indisponible";
}
