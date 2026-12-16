# Date, heure et notifications (com.aso.datetime) — v0.1.0

Barre : `15 déc.  15:10  🔔` (pastille si notifications non lues). Clic : popup avec l'historique des
notifications (gauche) et le calendrier (droite). Clic milieu : active/désactive « Ne pas déranger ».

```bash
kpackagetool6 -t Plasma/Applet -i plasmoids/com.aso.datetime/package    # puis -u pour les mises à jour
plasmoidviewer -a plasmoids/com.aso.datetime/package                    # test rapide (plasma-sdk)
```

- Formats de date/heure : `dateFormat` et `timeFormat` en haut de `contents/ui/main.qml`.
- Important : les notifications sont reçues par le serveur de notifications de Plasma, fourni par l'applet
  officielle « Notifications » (dans la zone de notification). Garde-la activée (tu peux la masquer),
  sinon ni les pop-ups ni l'historique ne fonctionneront.
- Les évènements d'agenda ne sont pas affichés (il faudrait Akonadi/KOrganizer).

## Personnalisation (clic droit sur le widget → Configurer…)
7 pages : **Heure et date** (24 h / 12 h / secondes / formats personnalisés, disposition une ou deux lignes),
**Texte** (police, taille, gras, italique, couleur, opacité), **Cloche** (3 icônes au choix, taille, couleur, pastille point ou nombre,
position, clic du milieu), **Fond et opacité** (pilule, arrondi, marges, survol), **Fenêtre** (taille, panneaux affichés, ordre, opacité),
**Notifications** (boutons, icônes, lignes, nombre max) et **Calendrier** (premier jour, numéros de semaine, forme et couleur du jour, formats).
Les réglages vivent dans `contents/config/main.xml` (schéma) et `contents/ui/config*.qml` (pages).
