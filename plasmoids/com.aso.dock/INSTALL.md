# Dock Flottant (`com.aso.dock`) — v0.1.0

Dock KDE Plasma 6 modulaire en îlot vitré pour le bas de l'écran : affiche les applications épinglées et les fenêtres ouvertes avec indicateur cyan actif, zoom doux au survol, gestion multi-fenêtres et menu contextuel épuré.

## Emplacement dans `plasma-perso`

Copie le dossier `com.aso.dock` dans `plasmoids/` de ton dépôt local `plasma-perso` :

```
plasma-perso/plasmoids/com.aso.dock
```

## Structure modulaire

```
plasmoids/com.aso.dock
├── INSTALL.md
└── package
    ├── metadata.json
    └── contents
        ├── code/dock.js
        ├── config/
        │   ├── config.qml
        │   └── main.xml
        └── ui/
            ├── main.qml
            ├── DockBar.qml
            ├── DockItem.qml
            ├── DockContextMenu.qml
            ├── GroupWindowPopup.qml
            ├── configGeneral.qml
            ├── configBehavior.qml
            └── configLook.qml
```

## Installation et test en local (sans push GitHub)

```bash
kpackagetool6 -t Plasma/Applet -i plasmoids/com.aso.dock/package    # puis -u pour mettre à jour
plasmoidviewer -a plasmoids/com.aso.dock/package                    # test rapide (plasma-sdk)
```

Clic droit sur le dock → **Configurer…** pour ajuster les 3 pages (**Général**, **Comportement**, **Apparence**).
Pour le mode auto-masqué intelligent sur un panneau Plasma : clic droit sur le panneau bas → **Afficher la configuration du panneau** → **Visibilité : Masquer automatiquement / Éviter les fenêtres** et **Largeur : Ajuster au contenu**.
