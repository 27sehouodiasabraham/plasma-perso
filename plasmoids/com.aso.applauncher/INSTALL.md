# Lanceur Spatial Adaptatif (`com.aso.applauncher`) — v0.1.0

Lanceur d'applications KDE Plasma 6 modulaire avec voile transparent opaque, barre de recherche pilule cyan, rangée d'essentiels épinglés, filtres de catégories en un clic, mode palette de commandes dès la saisie (apps, calculs rapides, actions système) et panneau latéral d'actions rapides.

## Emplacement dans `plasma-perso`

Copie le dossier `com.aso.applauncher` dans `plasmoids/` de ton dépôt local `plasma-perso` :

```
plasma-perso/plasmoids/com.aso.applauncher
```

## Structure modulaire

```
plasmoids/com.aso.applauncher
├── INSTALL.md
└── package
    ├── metadata.json
    └── contents
        ├── code/util.js
        ├── config/
        │   ├── config.qml
        │   └── main.xml
        └── ui/
            ├── main.qml
            ├── LauncherView.qml
            ├── SearchBar.qml
            ├── PinnedRow.qml
            ├── CategoryBar.qml
            ├── AppGridItem.qml
            ├── CommandResultRow.qml
            ├── QuickActionsPanel.qml
            ├── configGeneral.qml
            ├── configCategories.qml
            └── configLook.qml
```

## Installation et test en local (sans push GitHub)

```bash
kpackagetool6 -t Plasma/Applet -i plasmoids/com.aso.applauncher/package    # puis -u pour mettre à jour
plasmoidviewer -a plasmoids/com.aso.applauncher/package                    # test rapide (plasma-sdk)
```

Clic droit sur le widget → **Configurer…** pour personnaliser les 3 onglets (**Général**, **Catégories**, **Apparence**).
