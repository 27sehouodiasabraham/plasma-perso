# Écran de verrouillage (`com.aso.lockscreen`) — v0.1.0

Plasmoid KDE Plasma 6 fidèle à l'écran de verrouillage demandé : fond transparent opaque, horloge et date centrées, avatar utilisateur système (repli sur `contents/ui/assets/default-avatar.jpg`), carte glassmorphique, champ mot de passe cyan et bouton d'alimentation discret.

## Emplacement dans `plasma-perso`

Copie le dossier `com.aso.lockscreen` dans `plasmoids/` de ton dépôt local `plasma-perso` :

```
plasma-perso/plasmoids/com.aso.lockscreen
```

## Installation et test en local

```bash
kpackagetool6 -t Plasma/Applet -i plasmoids/com.aso.lockscreen/package    # puis -u pour les mises à jour
plasmoidviewer -a plasmoids/com.aso.lockscreen/package                    # test rapide (plasma-sdk)
```

Clic droit sur le widget → **Configurer…** pour personnaliser les 4 pages : **Arrière-plan**, **Horloge et date**, **Profil et avatar**, **Carte et apparence**.
