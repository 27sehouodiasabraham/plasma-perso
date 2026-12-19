.pragma library

// Définitions normalisées (0..1) des dispositions de fenêtres style Windows 11.
var SNAP_LAYOUTS = [
    {
        id: "split-2",
        name: "50 / 50",
        count: 2,
        zones: [
            { x: 0.0, y: 0.0, w: 0.5, h: 1.0 },
            { x: 0.5, y: 0.0, w: 0.5, h: 1.0 }
        ]
    },
    {
        id: "split-65-35",
        name: "65 / 35",
        count: 2,
        zones: [
            { x: 0.0,  y: 0.0, w: 0.65, h: 1.0 },
            { x: 0.65, y: 0.0, w: 0.35, h: 1.0 }
        ]
    },
    {
        id: "triple-col",
        name: "3 col",
        count: 3,
        zones: [
            { x: 0.0,         y: 0.0, w: 1.0 / 3.0, h: 1.0 },
            { x: 1.0 / 3.0,   y: 0.0, w: 1.0 / 3.0, h: 1.0 },
            { x: 2.0 / 3.0,   y: 0.0, w: 1.0 / 3.0, h: 1.0 }
        ]
    },
    {
        id: "focus-stack",
        name: "1 + 2",
        count: 3,
        zones: [
            { x: 0.0, y: 0.0, w: 0.5, h: 1.0 },
            { x: 0.5, y: 0.0, w: 0.5, h: 0.5 },
            { x: 0.5, y: 0.5, w: 0.5, h: 0.5 }
        ]
    },
    {
        id: "grid-4",
        name: "2 × 2",
        count: 4,
        zones: [
            { x: 0.0, y: 0.0, w: 0.5, h: 0.5 },
            { x: 0.5, y: 0.0, w: 0.5, h: 0.5 },
            { x: 0.0, y: 0.5, w: 0.5, h: 0.5 },
            { x: 0.5, y: 0.5, w: 0.5, h: 0.5 }
        ]
    }
];

function getLayoutById(layoutId) {
    for (var i = 0; i < SNAP_LAYOUTS.length; i++) {
        if (SNAP_LAYOUTS[i].id === layoutId) {
            return SNAP_LAYOUTS[i];
        }
    }
    return SNAP_LAYOUTS[0];
}

function getEnabledLayouts(cfg) {
    var out = [];
    for (var i = 0; i < SNAP_LAYOUTS.length; i++) {
        var lay = SNAP_LAYOUTS[i];
        if (lay.count === 2 && cfg && cfg.showTwoLayouts === false) continue;
        if (lay.count === 3 && cfg && cfg.showThreeLayouts === false) continue;
        if (lay.count === 4 && cfg && cfg.showFourLayouts === false) continue;
        out.push(lay);
    }
    return out.length > 0 ? out : [SNAP_LAYOUTS[0]];
}

function shellQuote(value) {
    return "'" + String(value).replace(/'/g, "'\\''") + "'";
}

function encodeZonesParam(zones) {
    var parts = [];
    for (var i = 0; i < zones.length; i++) {
        var z = zones[i];
        parts.push(
            Number(z.x).toFixed(4) + "," +
            Number(z.y).toFixed(4) + "," +
            Number(z.w).toFixed(4) + "," +
            Number(z.h).toFixed(4)
        );
    }
    return parts.join(";");
}
