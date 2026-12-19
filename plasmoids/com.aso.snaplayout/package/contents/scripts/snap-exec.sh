#!/usr/bin/env bash
set -euo pipefail

# Moteur KWin 6 (Wayland & X11) pour Snap Layouts ASO.
# Usage :
#   snap-exec.sh single "<zones>" <zoneIndex> <gapPx> <outerMarginPx>
#   snap-exec.sh auto   "<zones>" <gapPx> <outerMarginPx>
#   snap-exec.sh reset

MODE="${1:-}"
ZONES_RAW="${2:-}"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TMP_JS="$(mktemp /tmp/aso-snap-XXXXXX.js)"
PLUGIN_NAME="aso_snap_$$"

cleanup() {
  rm -f "$TMP_JS"
  if command -v qdbus6 >/dev/null 2>&1; then
    qdbus6 org.kde.KWin /Scripting org.kde.kwin.Scripting.unloadScript "$PLUGIN_NAME" >/dev/null 2>&1 || true
  elif command -v busctl >/dev/null 2>&1; then
    busctl call --user org.kde.KWin /Scripting org.kde.kwin.Scripting unloadScript s "$PLUGIN_NAME" >/dev/null 2>&1 || true
  fi
}
trap cleanup EXIT

run_kwin_js() {
  local js_file="$1"
  if command -v qdbus6 >/dev/null 2>&1; then
    local script_id
    script_id="$(qdbus6 org.kde.KWin /Scripting org.kde.kwin.Scripting.loadScript "$js_file" "$PLUGIN_NAME" 2>/dev/null || true)"
    if [ -n "$script_id" ]; then
      qdbus6 org.kde.KWin "/Scripting/Script${script_id}" org.kde.kwin.Script.run >/dev/null 2>&1 || true
      qdbus6 org.kde.KWin /Scripting org.kde.kwin.Scripting.start >/dev/null 2>&1 || true
    fi
  elif command -v busctl >/dev/null 2>&1; then
    local out script_id
    out="$(busctl call --user org.kde.KWin /Scripting org.kde.kwin.Scripting loadScript ss "$js_file" "$PLUGIN_NAME" 2>/dev/null || true)"
    script_id="$(echo "$out" | awk '{print $2}')"
    if [ -n "$script_id" ]; then
      busctl call --user org.kde.KWin "/Scripting/Script${script_id}" org.kde.kwin.Script run >/dev/null 2>&1 || true
      busctl call --user org.kde.KWin /Scripting org.kde.kwin.Scripting start >/dev/null 2>&1 || true
    fi
  else
    echo "Erreur : ni qdbus6 ni busctl disponible." >&2
    exit 1
  fi
}

if [ "$MODE" = "single" ]; then
  ZONE_IDX="${3:-0}"
  GAP="${4:-6}"
  MARGIN="${5:-6}"

  cat <<EOF > "$TMP_JS"
(function () {
    var raw = "${ZONES_RAW}";
    var idx = ${ZONE_IDX};
    var gap = ${GAP};
    var margin = ${MARGIN};

    var active = workspace.activeWindow;
    if (!active || !active.normalWindow) {
        return;
    }

    var parts = raw.split(";").filter(function (s) { return s.length > 0; });
    if (idx < 0 || idx >= parts.length) {
        return;
    }
    var vals = parts[idx].split(",").map(Number);
    var area = workspace.clientArea(KWin.MaximizeArea, active);
    var usableW = area.width - margin * 2;
    var usableH = area.height - margin * 2;

    var x = area.x + margin + usableW * vals[0];
    var y = area.y + margin + usableH * vals[1];
    var w = usableW * vals[2];
    var h = usableH * vals[3];

    if (vals[0] > 0.001) { x += gap / 2; w -= gap / 2; }
    if (vals[0] + vals[2] < 0.999) { w -= gap / 2; }
    if (vals[1] > 0.001) { y += gap / 2; h -= gap / 2; }
    if (vals[1] + vals[3] < 0.999) { h -= gap / 2; }

    if (active.setMaximize) {
        active.setMaximize(false, false);
    }
    active.frameGeometry = {
        x: Math.round(x),
        y: Math.round(y),
        width: Math.max(200, Math.round(w)),
        height: Math.max(150, Math.round(h))
    };
})();
EOF
  run_kwin_js "$TMP_JS"
  exit 0
fi

if [ "$MODE" = "auto" ]; then
  GAP="${3:-6}"
  MARGIN="${4:-6}"

  cat <<EOF > "$TMP_JS"
(function () {
    var raw = "${ZONES_RAW}";
    var gap = ${GAP};
    var margin = ${MARGIN};

    var parts = raw.split(";").filter(function (s) { return s.length > 0; });
    if (parts.length === 0) {
        return;
    }

    var active = workspace.activeWindow;
    var curDesktop = workspace.currentDesktop;
    var all = workspace.windowList();
    var candidates = [];

    // Récupère les fenêtres normales visibles sur le bureau courant (en priorité la fenêtre active).
    for (var i = all.length - 1; i >= 0; i--) {
        var win = all[i];
        if (!win || !win.normalWindow || win.minimized || win.skipTaskbar || win.specialWindow) {
            continue;
        }
        if (win.onAllDesktops || !win.desktops || win.desktops.length === 0 || win.desktops.indexOf(curDesktop) >= 0) {
            candidates.push(win);
        }
    }

    // Trie pour garder la fenêtre active en zone 0 (principale) et les autres par ordre empilé.
    if (active && candidates.indexOf(active) > 0) {
        candidates.splice(candidates.indexOf(active), 1);
        candidates.unshift(active);
    }

    if (candidates.length === 0) {
        return;
    }

    var refWin = candidates[0];
    var area = workspace.clientArea(KWin.MaximizeArea, refWin);
    var usableW = area.width - margin * 2;
    var usableH = area.height - margin * 2;
    var count = Math.min(candidates.length, parts.length);

    for (var z = 0; z < count; z++) {
        var target = candidates[z];
        var vals = parts[z].split(",").map(Number);

        var x = area.x + margin + usableW * vals[0];
        var y = area.y + margin + usableH * vals[1];
        var w = usableW * vals[2];
        var h = usableH * vals[3];

        if (vals[0] > 0.001) { x += gap / 2; w -= gap / 2; }
        if (vals[0] + vals[2] < 0.999) { w -= gap / 2; }
        if (vals[1] > 0.001) { y += gap / 2; h -= gap / 2; }
        if (vals[1] + vals[3] < 0.999) { h -= gap / 2; }

        if (target.setMaximize) {
            target.setMaximize(false, false);
        }
        target.frameGeometry = {
            x: Math.round(x),
            y: Math.round(y),
            width: Math.max(200, Math.round(w)),
            height: Math.max(150, Math.round(h))
        };
    }

    workspace.activeWindow = refWin;
})();
EOF
  run_kwin_js "$TMP_JS"
  exit 0
fi

if [ "$MODE" = "style" ]; then
  if [ -x "$SCRIPT_DIR/../kwin/apply-window-style.sh" ]; then
    bash "$SCRIPT_DIR/../kwin/apply-window-style.sh"
  fi
  exit 0
fi

echo "Usage: $0 {single|auto|style} ..." >&2
exit 1
