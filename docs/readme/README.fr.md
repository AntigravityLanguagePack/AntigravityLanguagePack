<p align="center"><img src="../../assets/logo.svg" width="128" alt="Antigravity Language Pack logo"></p>

# Antigravity Language Pack

[English](../../README.md) | [简体中文](README.zh-CN.md) | [繁體中文](README.zh-TW.md) | [日本語](README.ja.md) | [한국어](README.ko.md) | [Español](README.es.md) | **Français** | [Deutsch](README.de.md) | [Português (Brasil)](README.pt-BR.md) | [Русский](README.ru.md)

Changement natif de la langue de l'interface pour l'application de bureau Google Antigravity sous Windows et macOS. Choisissez une langue dans **Paramètres > Apparence > Langue d'affichage**. Le changement s'applique immédiatement, sans redémarrage.

Projet communautaire non officiel. Sans lien avec Google.

<p align="center"><img src="../../assets/screenshots/fr.png" width="800" alt="Antigravity en français"></p>

## Langues

Anglais, chinois simplifié, chinois traditionnel, japonais, coréen, espagnol, français, allemand, portugais (Brésil), russe, ou langue du système.

Chaque langue comprend plus de 5 400 chaînes et 127 modèles pour le texte dynamique (nombres, durées, quotas).

## Installation

Téléchargez la dernière version du paquet depuis [Releases](https://github.com/AntigravityLanguagePack/AntigravityLanguagePack/releases).

Le programme d'installation demande d'abord une langue : choisissez-la avec les flèches haut et bas, puis appuyez sur Entrée. Cette langue est utilisée par le programme d'installation et comme langue d'affichage d'Antigravity.

Une fois l'installation réussie, le programme d'installation fait le ménage : le dossier décompressé est supprimé à la fermeture de sa fenêtre, ainsi que les zip `agy-i18n-*` et les anciennes versions décompressées situés à côté. Pour les conserver, ajoutez `-KeepDownloads` (Windows) ou `--keep-downloads` (macOS).

**Proposition d'étoile.** À la fin d'une installation dans la fenêtre de l'installateur, celui-ci propose d'ajouter une étoile au projet sur GitHub. Si la CLI GitHub (`gh`) est installée et connectée, Entrée ajoute l'étoile avec votre compte GitHub ; sinon, Entrée ouvre la page GitHub. Appuyez sur `n` pour passer. La question n'est posée qu'une fois, et jamais avec `-NonInteractive` (Windows) ou `--non-interactive` (macOS).

### Windows

1. Décompressez `agy-i18n-<version>-windows.zip`. Si le Contrôle intelligent des applications est activé, faites un clic droit sur le zip, ouvrez Propriétés et cochez **Débloquer** avant de décompresser.
2. Quittez complètement Antigravity, y compris l'icône de la zone de notification.
3. Exécutez `install.cmd`.

### macOS

1. Décompressez `agy-i18n-<version>-macos.zip`.
2. Quittez Antigravity.
3. Exécutez `install.command`. Si macOS le bloque, faites un clic droit et choisissez Ouvrir, ou exécutez `bash install.command`.
4. Si macOS indique que Terminal n'a pas pu modifier des apps, autorisez Terminal dans **Réglages Système > Confidentialité et sécurité > Gestion des apps**, puis relancez.

### Installer avec un agent IA

Collez ce texte dans un agent de programmation IA (par exemple l'agent d'Antigravity). Il télécharge et vérifie le paquet, puis ouvre l'installateur ; c'est vous qui choisissez la langue et quittez Antigravity.

```text
Installe le module linguistique pour Antigravity (https://github.com/AntigravityLanguagePack/AntigravityLanguagePack) sur cet ordinateur :
1. Vérifie le système d'exploitation. Seuls Windows et macOS sont pris en charge ; sinon, arrête-toi et préviens-moi.
2. Lis https://api.github.com/repos/AntigravityLanguagePack/AntigravityLanguagePack/releases/latest et télécharge agy-i18n-<version>-windows.zip ou agy-i18n-<version>-macos.zip dans mon dossier Téléchargements.
3. Calcule le SHA-256 du fichier et compare-le au champ "digest" de ce fichier dans les données de la version. S'ils diffèrent, supprime le fichier et arrête-toi.
4. Décompresse-le à côté du zip. Sous Windows, exécute d'abord Unblock-File sur le zip.
5. Ouvre l'installateur dans une nouvelle fenêtre au lieu de l'exécuter ici. Windows : Start-Process "<dossier décompressé>\install.cmd". macOS : open "<dossier décompressé>/install.command". Ne ferme pas Antigravity et ne force pas sa fermeture ; l'installateur attend que je le quitte.
6. Dis-moi de choisir ma langue dans la fenêtre de l'installateur et de quitter Antigravity quand il le demande. À la fin, l'installateur demande si je veux ajouter une étoile au projet sur GitHub.
```

## Désinstallation

- Windows : ouvrez **Paramètres > Applications**, trouvez « Pack de langue Antigravity » et choisissez **Désinstaller**. Ou appuyez sur Win+R, collez `%LOCALAPPDATA%\agy-i18n\uninstall.cmd`, puis appuyez sur Entrée.
- macOS : double-cliquez sur **Désinstaller le pack de langue Antigravity** dans le dossier Applications de votre dossier personnel (dans le Finder, appuyez sur Maj+Commande+H et ouvrez Applications). Ou exécutez `bash ~/Library/Application\ Support/agy-i18n/uninstall.command` dans Terminal.

Le `app.asar` d'origine est reconstruit octet par octet et vérifié par SHA-256.

## Mises à jour et auto-réparation

Les mises à jour d'Antigravity remplacent `app.asar`, ce qui supprime le pack de langue. Deux mécanismes le restaurent :

- **Pont de mise à jour.** Lorsqu'Antigravity installe une mise à jour, un script à usage unique attend la fin du programme d'installation, réapplique le pack et relance Antigravity.
- **Auto-réparation** (activée par défaut). Windows : une tâche planifiée `\agy-i18n\AutoHeal` s'exécute à l'ouverture de session et toutes les 5 minutes. macOS : un LaunchAgent `com.agy-i18n.autoheal` s'exécute lorsque `app.asar` change et toutes les 5 minutes. Chaque exécution dure quelques millisecondes puis se termine. Si Antigravity est ouvert, elle attend que vous le quittiez ; elle ne tue jamais le processus.

**Mises à jour du pack de langue** (activées par défaut). La tâche d'auto-réparation vérifie aussi sur GitHub si une nouvelle version du pack est publiée, au plus une fois toutes les 12 heures. La nouvelle version est téléchargée, vérifiée avec la somme SHA-256 que GitHub publie pour chaque version, puis installée en arrière-plan la prochaine fois qu'Antigravity est fermé ; une notification vous prévient une fois terminé. Pour désactiver cette fonction, lancez le programme d'installation avec `-NoAutoUpdate` (Windows) ou `--no-auto-update` (macOS). Les versions antérieures à 1.4.3 ne se mettent pas à jour elles-mêmes : installez une fois manuellement la 1.4.3 ou une version ultérieure.

Journaux : `%LOCALAPPDATA%\agy-i18n\logs` (Windows), `~/Library/Application Support/agy-i18n/logs` (macOS).

## Fonctionnement

- Le patcheur ajoute des fichiers à la fin de `app.asar` et une ligne `require` au point d'entrée principal. Aucun octet d'origine n'est déplacé.
- Un preload de session s'exécute dans un monde isolé avant les scripts de la page. Pas de port de débogage ni de processus résident. Le pack lui-même ne se connecte jamais à Internet ; seule la vérification des mises à jour décrite ci-dessus contacte GitHub.
- Seules les pages propres à Antigravity sont traduites. Les pages du navigateur intégré et les sites externes sont ignorés.
- Le texte est remplacé sur place dans les nœuds texte existants ; aucun nœud n'est ajouté ni supprimé. Revenir à l'anglais restaure le texte d'origine.
- Le code, les terminaux, les éditeurs, les messages de chat et les titres des conversations ne sont jamais traduits.
- Le sélecteur de langue clone une ligne de liste déroulante native de la page Paramètres ; il reprend donc les polices et le style de l'application.
- Les menus natifs, les menus de la zone de notification et les boîtes de dialogue sont traduits via des menus fantômes, afin que les recherches de libellés propres à Antigravity continuent de fonctionner.
- L'installation s'arrête si la vérification d'intégrité ASAR d'Electron est activée.

## Sécurité

- Lancez Antigravity avec la variable d'environnement `AGY_I18N=off` pour ignorer complètement le pack de langue.
- Toute erreur dans le pack laisse l'interface en anglais ; elle n'empêche jamais Antigravity de démarrer.
- Réinstaller Antigravity avec le programme d'installation officiel restaure toujours l'application d'origine.

## Traductions manquantes

Les nouvelles versions d'Antigravity ajoutent du texte. Pour le signaler :

1. Ouvrez Antigravity et parcourez les pages qui affichent du texte en anglais.
2. Exécutez `extract-strings.cmd` (extraire les textes non traduits, Windows) ou `node src/extract-strings.js`.
3. Joignez à [une issue](https://github.com/AntigravityLanguagePack/AntigravityLanguagePack/issues/new?template=missing-translation.yml) le fichier `agy-missing-strings.json` généré sur votre bureau.
4. Ajoutez une capture d'écran du texte non traduit. Avant de l'envoyer, recadrez ou floutez les informations personnelles : nom, adresse e-mail, photo de profil, titres de conversations, chemins de fichiers et noms de projets.

L'outil lit uniquement le cache local de l'interface et `app.asar`, et ne modifie rien.

## Développement

```bash
npm install
npm test                                              # unit tests
ELECTRON_BIN=/path/to/electron node test/e2e/run.js   # end-to-end test in real Electron (needs xvfb)
PWSH=/path/to/pwsh bash test/e2e/ps-test.sh           # Windows install/update/uninstall flow
bash test/e2e/mac-test.sh                             # macOS install/update/uninstall flow
npm run release                                       # build release zips
```

Incrémenter `version` dans `package.json` et pousser sur `main` publie une version via GitHub Actions.

## Limitations

- Application de bureau uniquement. L'IDE Antigravity (fork de VS Code) n'est pas encore pris en charge.
- Le texte ajouté dans les nouvelles versions d'Antigravity reste en anglais jusqu'à la mise à jour du dictionnaire.

## Licence

MIT
