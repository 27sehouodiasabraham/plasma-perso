# Bureau ASO Floating Glass (`com.aso.desktop`)

Thème global et disposition de bureau Plasma 6 (**Floating Glass Islands**).

## Architecture autonome (Appels API Plasma)
Ce dossier **ne duplique aucun code de widget**. Le script `contents/layouts/org.kde.plasma.desktop-layout.js` appelle uniquement les widgets autonomes par leur identifiant Plasma (`addWidget("com.aso.*")`) :
- **Îlot haut gauche** : `com.aso.applauncher` + `com.aso.windowswitcher`
- **Îlot haut centre** : `com.aso.datetime`
- **Îlot haut droit** : `com.aso.quicksettings`
- **Dock flottant bas** : `com.aso.dock`

Ainsi, toute mise à jour d'un dossier dans `plasmoids/` (`kpackagetool6 -t Plasma/Applet -u plasmoids/<id>/package`) s'active directement sur le bureau sans modifier `com.aso.desktop`.

## Fonds d'écran inclus
Les 10 fonds d'écran par défaut se trouvent dans `package/contents/wallpapers/`.

## Installation et activation locale

```bash
# Installer ou mettre à jour tout l'environnement (widgets + bureau + fonds d'écran)
bash scripts/install.sh

# Ou installer uniquement le bureau :
kpackagetool6 -t Plasma/LookAndFeel -i plasmoids/com.aso.desktop/package
plasma-apply-lookandfeel -a com.aso.desktop --resetLayout
```
