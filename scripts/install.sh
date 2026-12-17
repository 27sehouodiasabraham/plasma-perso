#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WALLPAPER_DEST="$HOME/.local/share/wallpapers/aso-desktop"

install_or_upgrade() {
  local pkg_type="$1"
  local pkg_path="$2"
  local pkg_id
  pkg_id="$(basename "$(dirname "$pkg_path")")"

  if kpackagetool6 -t "$pkg_type" -s "$pkg_id" >/dev/null 2>&1; then
    echo "Mise à jour [$pkg_type] : $pkg_id"
    kpackagetool6 -t "$pkg_type" -u "$pkg_path"
  else
    echo "Installation [$pkg_type] : $pkg_id"
    kpackagetool6 -t "$pkg_type" -i "$pkg_path"
  fi
}

echo "==> 1. Installation des widgets autonomes (plasmoids/)"
for pkg in "$ROOT_DIR"/plasmoids/com.aso.*/package; do
  if [ -d "$pkg" ]; then
    pkg_id="$(basename "$(dirname "$pkg")")"
    if [ "$pkg_id" = "com.aso.desktop" ]; then
      continue
    fi
    install_or_upgrade "Plasma/Applet" "$pkg"
  fi
done

echo "==> 2. Copie des 10 fonds d'écran du bureau"
mkdir -p "$WALLPAPER_DEST"
cp -f "$ROOT_DIR"/plasmoids/com.aso.desktop/package/contents/wallpapers/*.jpg "$WALLPAPER_DEST/"

echo "==> 3. Installation du bureau global (plasmoids/com.aso.desktop)"
install_or_upgrade "Plasma/LookAndFeel" "$ROOT_DIR/plasmoids/com.aso.desktop/package"

echo "==> 4. Application du layout Floating Glass et du fond d'écran par défaut"
plasma-apply-lookandfeel -a com.aso.desktop --resetLayout || true
if command -v plasma-apply-wallpaperimage >/dev/null 2>&1; then
  plasma-apply-wallpaperimage "$WALLPAPER_DEST/01-aurora-teal.jpg" || true
fi

echo "Terminé ! Chaque widget reste autonome dans plasmoids/com.aso.*."
