#!/usr/bin/env bash
set -euo pipefail

# Met à jour un seul widget autonome et recharge le bureau sans réinstaller com.aso.desktop
# Usage : bash scripts/update-widget.sh com.aso.dock

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WIDGET_ID="${1:-}"

if [ -z "$WIDGET_ID" ]; then
  echo "Usage : $0 <id-du-widget> (ex. com.aso.dock)"
  exit 1
fi

PKG_PATH="$ROOT_DIR/plasmoids/$WIDGET_ID/package"
if [ ! -d "$PKG_PATH" ]; then
  echo "Erreur : dossier introuvable -> $PKG_PATH"
  exit 1
fi

if kpackagetool6 -t Plasma/Applet -s "$WIDGET_ID" >/dev/null 2>&1; then
  kpackagetool6 -t Plasma/Applet -u "$PKG_PATH"
else
  kpackagetool6 -t Plasma/Applet -i "$PKG_PATH"
fi

if systemctl --user is-active --quiet plasma-plasmashell.service 2>/dev/null; then
  systemctl --user restart plasma-plasmashell.service
else
  kquitapp6 plasmashell >/dev/null 2>&1 || true
  nohup plasmashell --replace >/dev/null 2>&1 &
fi

echo "Widget $WIDGET_ID mis à jour et activé sur le bureau."
