# Fenêtres et bureaux (com.aso.windowswitcher) — v0.2.0

Widget modulaire Plasma 6 adapté à l'architecture **Floating Glass Islands** (îlot vitré sombre `#0b161c` et accent cyan `#45d0db`).

## Fonctionnalités v0.2.0
- **Îlot vitré flottant** : conteneur pilule translucide harmonisé avec `com.aso.dock` et `com.aso.applauncher` (désactivable dans *Apparence* pour un panneau classique).
- **Compteur de fenêtres en direct** : pastille cyan indiquant le nombre réel de fenêtres ouvertes via `TaskManager.TasksModel`.
- **Pilules des bureaux virtuels** : indicateurs interactifs des bureaux virtuels (`TaskManager.VirtualDesktopInfo`) avec clic direct pour changer de bureau et prise en charge de la molette de souris.
- **2 boutons entièrement configurables** : effets KWin (`ExposeAll`, `Grid View`, `Overview`, `Expose`, `ExposeClass`, `Show Desktop`) ou commande shell personnalisée, clic milieu vers *Vue d'ensemble*.

## Installation / Mise à jour locale

```bash
# Première installation
kpackagetool6 -t Plasma/Applet -i plasmoids/com.aso.windowswitcher/package

# Mise à jour depuis la v0.1.0
kpackagetool6 -t Plasma/Applet -u plasmoids/com.aso.windowswitcher/package
```

## Test rapide sans installation

```bash
plasmoidviewer -a plasmoids/com.aso.windowswitcher/package
```
