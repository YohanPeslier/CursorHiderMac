# CursorHiderMac

# CursorHiderMac

Petit utilitaire macOS écrit en Swift permettant de **masquer automatiquement le curseur de la souris après quelques secondes d'inactivité**.

Dès que la souris ou le trackpad bouge, le curseur réapparaît.

## Fonctionnement

CursorHider surveille la position du curseur :

* après **2 secondes sans mouvement**, le curseur est masqué ;
* dès qu'un mouvement de souris ou de trackpad est détecté, le curseur réapparaît ;
* le programme fonctionne en arrière-plan ;
* il peut être lancé automatiquement à chaque ouverture de session macOS.

Le délai peut être modifié directement dans le fichier Swift.

```swift
let hideDelay: TimeInterval = 2.0
```

Par exemple :

```swift
let hideDelay: TimeInterval = 1.0
```

pour masquer le curseur après 1 seconde.

---

## Compatibilité

Développé et testé sur :

* macOS 26
* Apple Silicon
* MacBook Air M5

Le projet utilise CoreGraphics ainsi qu'une fonction privée du framework macOS `SkyLight` afin de pouvoir modifier le curseur même lorsque CursorHider n'est pas l'application au premier plan.

> ⚠️ `SkyLight` est un framework privé de macOS. Apple peut modifier son fonctionnement lors d'une future mise à jour de macOS.

---

# Installation

## 1. Cloner le projet

```bash
git clone git@github.com:YohanPeslier/CursorHiderMac.git
cd CursorHiderMac
```

Ou avec HTTPS :

```bash
git clone https://github.com/YohanPeslier/CursorHiderMac.git
cd CursorHiderMac
```

---

## 2. Vérifier que Swift est installé

```bash
swift --version
```

Si Swift n'est pas disponible :

```bash
xcode-select --install
```

---

## 3. Compiler CursorHider

Depuis le dossier du projet :

```bash
swiftc CursorHider.swift \
-o CursorHider \
-framework CoreGraphics \
-F /System/Library/PrivateFrameworks \
-framework SkyLight
```

Cela crée le binaire :

```text
CursorHider
```

---

# Test manuel

Lancer :

```bash
./CursorHider
```

Le Terminal doit afficher quelque chose comme :

```text
CursorHider démarré
Masquage après 2.0 secondes.
Ctrl+C pour quitter.
```

Laisser ensuite la souris immobile.

Après environ 2 secondes, le curseur doit disparaître.

Bouger le trackpad ou la souris pour le faire réapparaître.

Pour arrêter CursorHider :

```text
Ctrl+C
```

---

# Création de CursorHider.app

Pour utiliser CursorHider comme une application macOS invisible en arrière-plan :

```bash
APP="$HOME/Applications/CursorHider.app"

mkdir -p "$APP/Contents/MacOS"

cp "./CursorHider" "$APP/Contents/MacOS/CursorHider"

chmod +x "$APP/Contents/MacOS/CursorHider"
```

Créer ensuite le fichier `Info.plist` :

```bash
cat > "$APP/Contents/Info.plist" <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key>
    <string>CursorHider</string>

    <key>CFBundleIdentifier</key>
    <string>local.cursorhider</string>

    <key>CFBundleName</key>
    <string>CursorHider</string>

    <key>CFBundleDisplayName</key>
    <string>CursorHider</string>

    <key>CFBundlePackageType</key>
    <string>APPL</string>

    <key>CFBundleShortVersionString</key>
    <string>1.0</string>

    <key>CFBundleVersion</key>
    <string>1</string>

    <key>LSUIElement</key>
    <true/>
</dict>
</plist>
EOF
```

Vérifier le fichier :

```bash
plutil -lint "$APP/Contents/Info.plist"
```

Puis signer localement l'application :

```bash
codesign --force --sign - "$APP"
```

---

## Tester l'application

```bash
open ~/Applications/CursorHider.app
```

CursorHider fonctionne alors sans fenêtre et sans icône permanente dans le Dock.

Pour vérifier que le processus tourne :

```bash
pgrep -fl CursorHider
```

---

# Démarrage automatique avec LaunchAgent

CursorHider peut être démarré automatiquement à chaque ouverture de session macOS grâce à `launchd`.

Créer le dossier si nécessaire :

```bash
mkdir -p "$HOME/Library/LaunchAgents"
mkdir -p "$HOME/Library/Logs"
```

Créer le fichier :

```bash
nano ~/Library/LaunchAgents/local.cursorhider.plist
```

Avec le contenu suivant :

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">

<plist version="1.0">
<dict>

    <key>Label</key>
    <string>local.cursorhider</string>

    <key>ProgramArguments</key>
    <array>
        <string>/Users/VOTRE_UTILISATEUR/Applications/CursorHider.app/Contents/MacOS/CursorHider</string>
    </array>

    <key>RunAtLoad</key>
    <true/>

    <key>KeepAlive</key>
    <true/>

    <key>ThrottleInterval</key>
    <integer>5</integer>

    <key>StandardOutPath</key>
    <string>/Users/VOTRE_UTILISATEUR/Library/Logs/CursorHider.log</string>

    <key>StandardErrorPath</key>
    <string>/Users/VOTRE_UTILISATEUR/Library/Logs/CursorHider-error.log</string>

</dict>
</plist>
```

Remplacer :

```text
VOTRE_UTILISATEUR
```

par le nom de votre compte macOS.

Par exemple :

```text
/Users/yohan/Applications/CursorHider.app/Contents/MacOS/CursorHider
```

---

## Vérifier le LaunchAgent

```bash
plutil -lint ~/Library/LaunchAgents/local.cursorhider.plist
```

Puis le charger :

```bash
launchctl bootstrap \
gui/$(id -u) \
"$HOME/Library/LaunchAgents/local.cursorhider.plist"
```

Et démarrer immédiatement CursorHider :

```bash
launchctl kickstart -k gui/$(id -u)/local.cursorhider
```

---

# Vérifier que CursorHider fonctionne

```bash
launchctl print gui/$(id -u)/local.cursorhider
```

Ou :

```bash
pgrep -fl CursorHider
```

Si tout fonctionne, CursorHider sera désormais lancé automatiquement lors de l'ouverture de session.

---

# Logs

Logs standards :

```bash
cat ~/Library/Logs/CursorHider.log
```

Erreurs :

```bash
cat ~/Library/Logs/CursorHider-error.log
```

Suivre les logs en direct :

```bash
tail -f ~/Library/Logs/CursorHider.log
```

---

# Arrêter CursorHider

Pour arrêter le LaunchAgent :

```bash
launchctl bootout \
gui/$(id -u) \
"$HOME/Library/LaunchAgents/local.cursorhider.plist"
```

---

# Réactiver CursorHider

```bash
launchctl bootstrap \
gui/$(id -u) \
"$HOME/Library/LaunchAgents/local.cursorhider.plist"
```

Puis :

```bash
launchctl kickstart -k gui/$(id -u)/local.cursorhider
```

---

# Désinstallation

Arrêter le LaunchAgent :

```bash
launchctl bootout \
gui/$(id -u) \
"$HOME/Library/LaunchAgents/local.cursorhider.plist"
```

Supprimer le LaunchAgent :

```bash
rm ~/Library/LaunchAgents/local.cursorhider.plist
```

Supprimer l'application :

```bash
rm -rf ~/Applications/CursorHider.app
```

Supprimer éventuellement les logs :

```bash
rm -f ~/Library/Logs/CursorHider.log
rm -f ~/Library/Logs/CursorHider-error.log
```

---

# Particularité connue

Le contrôle du curseur depuis une application en arrière-plan n'est pas directement prévu par les API publiques classiques de macOS.

CursorHider utilise donc la propriété interne :

```text
SetsCursorInBackground
```

via le framework privé `SkyLight`.

Cela permet au programme de masquer le curseur même lorsqu'une autre application est active.

Cependant, il existe actuellement une petite limitation : lors d'un changement d'application ou de bureau macOS, il est préférable que le curseur soit visible au moment du changement. Certaines applications ou certains changements de bureau peuvent en effet modifier elles-mêmes l'état du curseur.

---

# Développement

Le projet est volontairement minimal :

```text
CursorHiderMac/
├── CursorHider.swift
├── README.md
└── .gitignore
```

Le binaire compilé n'est pas versionné.

Exemple de `.gitignore` :

```gitignore
.DS_Store
/CursorHider
*.app
.build/
```

---

# Licence

Projet personnel et expérimental.

L'utilisation du framework privé `SkyLight` signifie notamment que ce projet n'est pas destiné à être distribué sur le Mac App Store.
