.pragma library

function tryEvaluateMath(raw) {
    if (!raw) return null;
    var expr = String(raw).trim();
    if (expr.length < 3) return null;
    // Autorise uniquement chiffres, opérateurs arithmétiques de base, parenthèses, espaces, points et virgules
    if (!/^[0-9+\-*/().\s,%]+$/.test(expr)) return null;
    if (!/[+\-*/%]/.test(expr)) return null;

    var normalized = expr.replace(/,/g, ".");
    try {
        var fn = new Function("return (" + normalized + ");");
        var res = fn();
        if (typeof res === "number" && isFinite(res)) {
            var formatted = Number.isInteger(res) ? String(res) : String(Number(res.toFixed(6)));
            return {
                expression: expr,
                result: formatted
            };
        }
    } catch (e) {
        return null;
    }
    return null;
}

function getMatchingSystemActions(query) {
    var q = query ? String(query).toLowerCase().trim() : "";
    var actions = [
        { id: "lock", title: "Verrouiller la session", subtext: "loginctl lock-session", icon: "system-lock-screen", cmd: "loginctl lock-session" },
        { id: "sleep", title: "Mettre en veille", subtext: "systemctl suspend", icon: "system-suspend", cmd: "systemctl suspend" },
        { id: "reboot", title: "Redémarrer l'ordinateur", subtext: "systemctl reboot", icon: "system-reboot", cmd: "systemctl reboot" },
        { id: "shutdown", title: "Éteindre l'ordinateur", subtext: "systemctl poweroff", icon: "system-shutdown", cmd: "systemctl poweroff" },
        { id: "settings", title: "Configuration du système", subtext: "systemsettings", icon: "preferences-system", cmd: "systemsettings" }
    ];

    if (q.length === 0) return [];
    var out = [];
    for (var i = 0; i < actions.length; i++) {
        var item = actions[i];
        if (item.title.toLowerCase().indexOf(q) !== -1 || item.subtext.toLowerCase().indexOf(q) !== -1) {
            out.push(item);
        }
    }
    return out;
}

function categoryBucketLabel(rawName) {
    var s = rawName ? String(rawName).toLowerCase() : "";
    if (s.indexOf("develop") !== -1 || s.indexOf("dévelop") !== -1) return "Dev";
    if (s.indexOf("internet") !== -1 || s.indexOf("network") !== -1 || s.indexOf("réseau") !== -1) return "Web";
    if (s.indexOf("multimedia") !== -1 || s.indexOf("multimédia") !== -1 || s.indexOf("audio") !== -1 || s.indexOf("video") !== -1) return "Média";
    if (s.indexOf("graphic") !== -1 || s.indexOf("graph") !== -1) return "Création";
    if (s.indexOf("system") !== -1 || s.indexOf("système") !== -1 || s.indexOf("settings") !== -1 || s.indexOf("param") !== -1) return "Système";
    if (s.indexOf("office") !== -1 || s.indexOf("bureau") !== -1) return "Bureau";
    return rawName;
}
