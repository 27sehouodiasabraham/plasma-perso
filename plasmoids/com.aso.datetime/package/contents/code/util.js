.pragma library

function sameDay(a, b) {
    return a.getFullYear() === b.getFullYear()
        && a.getMonth() === b.getMonth()
        && a.getDate() === b.getDate();
}

// 42 cases (6 semaines) pour un mois. firstDow suit la convention Qt : 1 = lundi … 7 = dimanche.
function buildMonth(year, month, firstDow, today) {
    var first = new Date(year, month, 1);
    var qtDow = first.getDay() === 0 ? 7 : first.getDay();
    var offset = (qtDow - firstDow + 7) % 7;
    var cells = [];
    for (var i = 0; i < 42; i++) {
        var d = new Date(year, month, 1 - offset + i);
        cells.push({
            date: d,
            day: d.getDate(),
            inMonth: d.getMonth() === month,
            isToday: sameDay(d, today)
        });
    }
    return cells;
}

// Temps écoulé depuis une notification, en français.
function ago(date, now) {
    var t = date instanceof Date ? date.getTime() : new Date(date).getTime();
    if (isNaN(t)) return "";
    var min = Math.floor((now.getTime() - t) / 60000);
    if (min < 1) return "À l'instant";
    if (min < 60) return "Il y a " + min + " min";
    var h = Math.floor(min / 60);
    if (h < 24) return "Il y a " + h + " h";
    var j = Math.floor(h / 24);
    return "Il y a " + j + " j";
}

// ---- Formats d'heure et de date (codes Qt) ----
function timeFormat(mode, seconds, custom) {
    if (mode === 2) return custom && custom.length > 0 ? custom : "HH:mm";
    if (mode === 1) return seconds ? "h:mm:ss AP" : "h:mm AP";
    return seconds ? "HH:mm:ss" : "HH:mm";
}

function dateFormat(mode, custom) {
    switch (mode) {
    case 1: return "ddd d MMM";
    case 2: return "dddd d MMMM";
    case 3: return "dd/MM/yyyy";
    case 4: return custom && custom.length > 0 ? custom : "d MMM";
    default: return "d MMM";
    }
}

// Numéro de semaine ISO 8601.
function isoWeek(date) {
    var d = new Date(Date.UTC(date.getFullYear(), date.getMonth(), date.getDate()));
    var dayNum = d.getUTCDay() || 7;
    d.setUTCDate(d.getUTCDate() + 4 - dayNum);
    var yearStart = new Date(Date.UTC(d.getUTCFullYear(), 0, 1));
    return Math.ceil(((d - yearStart) / 86400000 + 1) / 7);
}
