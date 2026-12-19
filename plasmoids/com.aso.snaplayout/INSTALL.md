# Snap Layouts ASO (`com.aso.snaplayout`) — v0.1.0

Widget modulaire Plasma 6 permettant d'afficher et de disposer vos fenêtres côte à côte (2, 3 ou 4 applications ouvertes) à la manière de Windows 11, avec un style compact **Floating Glass Islands** (`#0b161c` / cyan `#45d0db`).

## Layouts inclus
- **2 fenêtres (50 / 50)** : côte à côte équilibré
- **2 fenêtres (65 / 35)** : fenêtre principale large + panneau latéral
- **3 fenêtres (33 / 33 / 33)** : 3 colonnes égales
- **3 fenêtres (Principale + 2)** : grande fenêtre à gauche + 2 fenêtres empilées à droite
- **4 fenêtres (Grille 2 × 2)** : 4 quadrants égaux

## Fonctionnement (Wayland & X11)
Utilise l'API native **KWin 6 Scripting** (`org.kde.KWin /Scripting`) via `package/contents/scripts/snap-exec.sh` pour déplacer et redimensionner proprement les vraies fenêtres avec des marges flottantes configurables.

## Style de fenêtre compact (optionnel)
Le dossier `package/contents/kwin/` inclut la palette `AsoFloatingGlass.colors` et un script `apply-window-style.sh` pour réduire l'épaisseur des bordures (`Tiny`) et activer la teinte vitrée sombre + accent cyan `#45d0db`.

## Installation et test local

```bash
# Test rapide sans installation
plasmoidviewer -a plasmoids/com.aso.snaplayout/package

# Installation locale
kpackagetool6 -t Plasma/Applet -i plasmoids/com.aso.snaplayout/package

# Mise à jour après modification
bash scripts/update-widget.sh com.aso.snaplayout
```
