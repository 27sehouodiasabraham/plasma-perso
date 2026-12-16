# Quick Settings (com.aso.quicksettings) — v0.2.0

## Dépendances (Kubuntu / Ubuntu + Plasma 6)

| Fonction | Outil utilisé | Paquet |
|---|---|---|
| Wi-Fi (liste, signal, connexion) | `nmcli` | `network-manager` |
| Bluetooth (appareils, RSSI, batterie) | `bluetoothctl`, `rfkill` | `bluez`, `rfkill` |
| Volume | `wpctl` (sinon `pactl`) | `wireplumber` / `pulseaudio-utils` |
| Luminosité | `busctl` (logind), sinon `brightnessctl` | `systemd`, `brightnessctl` (optionnel) |
| Profils d'énergie | `powerprofilesctl` | `power-profiles-daemon` |
| Mode nuit, schéma de couleurs | `kreadconfig6`, `kwriteconfig6`, `plasma-apply-colorscheme` | `libkf6config-bin`, `plasma-workspace` |
| Ne pas déranger | API `org.kde.notificationmanager` | `plasma-workspace` |
| Paramètres / verrouillage / extinction | `systemsettings`, `kcmshell6`, `loginctl`, `busctl` | inclus avec Plasma |

## Installer et tester

```bash
# depuis la racine du dépôt plasma-perso
kpackagetool6 -t Plasma/Applet -i plasmoids/com.aso.quicksettings/package    # première installation
kpackagetool6 -t Plasma/Applet -u plasmoids/com.aso.quicksettings/package    # mises à jour
# test rapide sans l'ajouter au panneau (paquet plasma-sdk) :
plasmoidviewer -a plasmoids/com.aso.quicksettings/package
# recharger le shell si besoin :
systemctl --user restart plasma-plasmashell.service
```

## Anciens réglages (désormais dans « Configurer… » > Comportement)

- `darkScheme` / `lightScheme` : noms des schémas de couleurs (défaut `BreezeDark` / `BreezeLight`).
  Liste disponible : `plasma-apply-colorscheme --list-schemes`.
- `nightTemperature` : température du mode nuit (défaut 4500 K).

## Comportement à connaître

- Mode sombre/clair : applique le schéma de couleurs ; les icônes et tuiles suivent automatiquement
  `Kirigami.Theme` (aucune couleur codée en dur).
- Mode nuit : active KWin Night Light en mode « température constante ». La désactivation ne touche pas à ton mode précédent.
- Bluetooth : le signal (RSSI) n'est fourni par BlueZ que pour les appareils vus pendant une recherche ;
  pour un appareil connecté sans RSSI, on affiche la batterie si l'appareil la rapporte.
  L'appairage avec code PIN n'est pas géré : utiliser « Paramètres Bluetooth… ».
- Wi-Fi : un réseau sécurisé jamais utilisé demande le mot de passe dans la liste ;
  les réseaux enregistrés se connectent en un clic.
- Mode avion : coupe le Wi-Fi et le Bluetooth ; le désactiver exécute `rfkill unblock all`.

## Personnalisation (clic droit sur le widget → Configurer…)
5 pages : **Barre du panneau** (éléments, icônes, taille, couleur, opacité, molette, clic du milieu), **Fonctionnalités** (chaque tuile,
ordre, colonnes, curseurs et boutons de l'en-tête), **Icônes** (toutes les icônes remplaçables), **Apparence** (taille de la fenêtre, tuiles,
couleur d'accent, police, couleur des icônes, opacité) et **Comportement** (fréquences d'actualisation, schémas sombre/clair,
température du mode nuit, seuil de batterie faible, volume > 100 %).
Les réglages de `Backend.qml` listés plus haut sont maintenant dans cette interface.
