#!/usr/bin/env bash
set -euo pipefail

# Applique le style compact Floating Glass aux fenêtres Plasma 6 / KWin :
# - Palette AsoFloatingGlass (#0b161c + bordure/focus cyan #45d0db)
# - Bordures réduites (Tiny) pour optimiser l'espace en affichage 2/3/4 fenêtres
# - Coins et ombre discrète harmonisés avec le bureau

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SCHEME_DEST="$HOME/.local/share/color-schemes"

mkdir -p "$SCHEME_DEST"
cp -f "$DIR/AsoFloatingGlass.colors" "$SCHEME_DEST/AsoFloatingGlass.colors"

if command -v plasma-apply-colorscheme >/dev/null 2>&1; then
  plasma-apply-colorscheme AsoFloatingGlass >/dev/null 2>&1 || true
fi

if command -v kwriteconfig6 >/dev/null 2>&1; then
  # Réduit l'épaisseur des bordures de fenêtres pour le multitâche côte à côte
  kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key BorderSize "Tiny"
  kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key BorderSizeAuto "false"
  kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key ButtonsOnLeft ""
  kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key ButtonsOnRight "IAX"
  kwriteconfig6 --file kwinrc --group Plugins --key blurEnabled "true"
  # Active une marge d'accrochage douce
  kwriteconfig6 --file kwinrc --group Windows --key BorderSnapZone "10"
  kwriteconfig6 --file kwinrc --group Windows --key WindowSnapZone "10"
fi

if command -v qdbus6 >/dev/null 2>&1; then
  qdbus6 org.kde.KWin /KWin reconfigure >/dev/null 2>&1 || true
elif command -v busctl >/dev/null 2>&1; then
  busctl call --user org.kde.KWin /KWin org.kde.KWin reconfigure >/dev/null 2>&1 || true
fi

echo "Style compact AsoFloatingGlass appliqué à KWin."
