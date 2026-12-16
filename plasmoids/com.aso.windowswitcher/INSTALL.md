# Fenêtres et bureaux (com.aso.windowswitcher) — v0.1.0

Deux boutons dans le panneau :
- icône « fenêtres » : toutes les fenêtres de tous les bureaux (action KWin `ExposeAll`)
- icône « bureaux » : grille des bureaux avec leurs fenêtres (action KWin `Grid View`)

```bash
kpackagetool6 -t Plasma/Applet -i plasmoids/com.aso.windowswitcher/package    # puis -u pour les mises à jour
```

Pour changer les actions : variables `leftAction` / `rightAction` en haut de `contents/ui/main.qml`
(`ExposeAll`, `Grid View`, `Overview`, `Expose`). Test en terminal :

```bash
busctl --user call org.kde.kglobalaccel /component/kwin org.kde.kglobalaccel.Component invokeShortcut s 'ExposeAll'
```

## Personnalisation (clic droit sur le widget → Configurer…)
- **Bouton 1 / Bouton 2** : afficher ou masquer, effet KWin (6 choix) ou **commande personnalisée**, icône au choix, infobulle, texte, couleur de l'icône.
- **Apparence** : taille des icônes, texte sur les boutons (police, taille, position), marges, espace, arrondi, couleurs et opacités
  (repos / survol / clic), orientation, ordre inversé, infobulles, opacité globale.
