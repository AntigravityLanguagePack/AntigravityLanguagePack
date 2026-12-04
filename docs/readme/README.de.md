<p align="center"><img src="../../assets/logo.svg" width="128" alt="Antigravity Language Pack logo"></p>

# Antigravity Language Pack

[English](../../README.md) | [简体中文](README.zh-CN.md) | [繁體中文](README.zh-TW.md) | [日本語](README.ja.md) | [한국어](README.ko.md) | [Español](README.es.md) | [Français](README.fr.md) | **Deutsch** | [Português (Brasil)](README.pt-BR.md) | [Русский](README.ru.md)

Native Umschaltung der Oberflächensprache für die Google-Antigravity-Desktop-App unter Windows und macOS. Wählen Sie eine Sprache unter **Einstellungen > Darstellung > Anzeigesprache**. Die Änderung wird sofort wirksam, ohne Neustart.

Inoffizielles Community-Projekt. Nicht mit Google verbunden.

<p align="center"><img src="../../assets/screenshots/de.png" width="800" alt="Antigravity auf Deutsch"></p>

## Sprachen

Englisch, vereinfachtes Chinesisch, traditionelles Chinesisch, Japanisch, Koreanisch, Spanisch, Französisch, Deutsch, Portugiesisch (Brasilien), Russisch oder Systemsprache verwenden.

Jede Sprache umfasst über 5.400 Texte und 127 Vorlagen für dynamische Texte (Anzahlen, Zeitdauern, Kontingente).

## Installation

Laden Sie das neueste Paket unter [Releases](https://github.com/AntigravityLanguagePack/AntigravityLanguagePack/releases) herunter.

Das Installationsprogramm fragt zuerst nach einer Sprache: Wählen Sie sie mit den Pfeiltasten nach oben und unten und drücken Sie die Eingabetaste. Diese Sprache gilt für das Installationsprogramm und als Anzeigesprache von Antigravity.

Nach einer erfolgreichen Installation räumt das Installationsprogramm auf: Der entpackte Ordner wird gelöscht, sobald sein Fenster geschlossen ist, ebenso `agy-i18n-*`-ZIP-Dateien und ältere entpackte Versionen daneben. Um sie zu behalten, verwenden Sie `-KeepDownloads` (Windows) oder `--keep-downloads` (macOS).

**Stern-Abfrage.** Am Ende einer Installation im Installationsfenster bietet das Installationsprogramm an, dem Projekt auf GitHub einen Stern zu geben. Wenn die GitHub CLI (`gh`) installiert und angemeldet ist, vergibt Enter den Stern mit Ihrem GitHub-Konto; andernfalls öffnet Enter die GitHub-Seite. Mit `n` überspringen Sie die Frage. Sie wird nur einmal gestellt und nie mit `-NonInteractive` (Windows) oder `--non-interactive` (macOS).

### Windows

1. Entpacken Sie `agy-i18n-<version>-windows.zip`. Wenn die Intelligente App-Steuerung aktiviert ist, klicken Sie mit der rechten Maustaste auf die ZIP-Datei, öffnen Sie „Eigenschaften“ und aktivieren Sie vor dem Entpacken **Zulassen**.
2. Beenden Sie Antigravity vollständig, einschließlich des Symbols im Infobereich.
3. Führen Sie `install.cmd` aus.

### macOS

1. Entpacken Sie `agy-i18n-<version>-macos.zip`.
2. Beenden Sie Antigravity.
3. Führen Sie `install.command` aus. Falls macOS dies blockiert, klicken Sie mit der rechten Maustaste darauf und wählen Sie „Öffnen“, oder führen Sie `bash install.command` aus.
4. Meldet macOS, dass Terminal daran gehindert wurde, Apps zu ändern, erlauben Sie Terminal unter **Systemeinstellungen > Datenschutz & Sicherheit > App-Verwaltung** und führen Sie das Skript erneut aus.

### Mit einem KI-Agenten installieren

Fügen Sie diesen Text in einen KI-Programmieragenten ein (zum Beispiel den Agenten von Antigravity). Er lädt das Paket herunter, prüft es und öffnet das Installationsprogramm; die Sprache wählen und Antigravity beenden Sie selbst.

```text
Installiere das Sprachpaket für Antigravity (https://github.com/AntigravityLanguagePack/AntigravityLanguagePack) auf diesem Computer:
1. Prüfe das Betriebssystem. Nur Windows und macOS werden unterstützt; bei allen anderen brich ab und sag mir Bescheid.
2. Lies https://api.github.com/repos/AntigravityLanguagePack/AntigravityLanguagePack/releases/latest und lade agy-i18n-<Version>-windows.zip bzw. agy-i18n-<Version>-macos.zip in meinen Downloads-Ordner herunter.
3. Berechne die SHA-256-Prüfsumme der Datei und vergleiche sie mit dem Feld "digest" dieser Datei in den Release-Daten. Stimmen sie nicht überein, lösche die Datei und brich ab.
4. Entpacke sie neben der ZIP-Datei. Führe unter Windows vorher Unblock-File für die ZIP-Datei aus.
5. Öffne das Installationsprogramm in einem neuen Fenster, statt es hier auszuführen. Windows: Start-Process "<entpackter Ordner>\install.cmd". macOS: open "<entpackter Ordner>/install.command". Schließe Antigravity nicht und beende es nicht zwangsweise; das Installationsprogramm wartet, bis ich es selbst beende.
6. Sag mir, dass ich im Installationsfenster meine Sprache wählen und Antigravity beenden soll, wenn es danach fragt. Am Ende fragt das Installationsprogramm, ob ich dem Projekt auf GitHub einen Stern geben möchte.
```

## Deinstallation

- Windows: Öffnen Sie **Einstellungen > Apps**, suchen Sie „Antigravity-Sprachpaket“ und wählen Sie **Deinstallieren**. Oder drücken Sie Win+R, fügen Sie `%LOCALAPPDATA%\agy-i18n\uninstall.cmd` ein und drücken Sie Enter.
- macOS: Doppelklicken Sie im Ordner „Programme“ Ihres Benutzerordners auf **Antigravity-Sprachpaket deinstallieren** (im Finder Umschalt+Befehl+H drücken und „Programme“ öffnen). Oder führen Sie im Terminal `bash ~/Library/Application\ Support/agy-i18n/uninstall.command` aus.

Die ursprüngliche `app.asar` wird byteweise identisch wiederhergestellt und per SHA-256 geprüft.

## Updates und Auto-Heal

Antigravity-Updates ersetzen `app.asar` und entfernen damit das Sprachpaket. Zwei Mechanismen stellen es wieder her:

- **Update-Brücke.** Wenn Antigravity ein Update installiert, wartet ein einmaliges Skript auf das Installationsprogramm, wendet das Paket erneut an und startet Antigravity neu.
- **Auto-Heal** (standardmäßig aktiv). Windows: Die geplante Aufgabe `\agy-i18n\AutoHeal` läuft bei der Anmeldung und alle 5 Minuten. macOS: Der LaunchAgent `com.agy-i18n.autoheal` läuft, wenn sich `app.asar` ändert, und alle 5 Minuten. Jeder Lauf dauert nur Millisekunden und wird dann beendet. Läuft Antigravity gerade, wird gewartet, bis Sie es beenden; der Prozess wird nie zwangsweise beendet.

**Updates des Sprachpakets** (standardmäßig aktiv). Die Auto-Heal-Aufgabe prüft außerdem höchstens alle 12 Stunden, ob auf GitHub eine neue Version des Sprachpakets veröffentlicht wurde. Eine neue Version wird heruntergeladen, mit der SHA-256-Prüfsumme verglichen, die GitHub für jedes Release veröffentlicht, und beim nächsten Mal, wenn Antigravity geschlossen ist, im Hintergrund installiert; eine Benachrichtigung meldet den Abschluss. Zum Deaktivieren führen Sie das Installationsprogramm mit `-NoAutoUpdate` (Windows) oder `--no-auto-update` (macOS) aus. Versionen vor 1.4.3 können sich nicht selbst aktualisieren; installieren Sie 1.4.3 oder neuer einmal manuell.

Protokolle: `%LOCALAPPDATA%\agy-i18n\logs` (Windows), `~/Library/Application Support/agy-i18n/logs` (macOS).

## Funktionsweise

- Der Patcher hängt Dateien an `app.asar` an und fügt dem Haupteinstiegspunkt eine `require`-Zeile hinzu. Keine ursprünglichen Bytes werden verschoben.
- Ein Session-Preload läuft in einer isolierten Welt vor den Seitenskripten. Kein Debugging-Port, kein residenter Prozess. Das Paket selbst geht nie online; nur die oben beschriebene Update-Prüfung kontaktiert GitHub.
- Nur die eigenen Seiten von Antigravity werden übersetzt. Eingebettete Browserseiten und externe Websites werden ignoriert.
- Text wird direkt in vorhandenen Textknoten ersetzt; Knoten werden nie hinzugefügt oder entfernt. Beim Zurückschalten auf Englisch wird der Originaltext wiederhergestellt.
- Code, Terminals, Editoren, Chatnachrichten und Unterhaltungstitel werden nie übersetzt.
- Die Sprachauswahl klont eine native Dropdown-Zeile aus der Einstellungsseite und passt sich so an Schriften und Stil der App an.
- Native Menüs, Infobereich-Menüs und Dialoge werden über Schattenmenüs übersetzt, sodass die eigenen Label-Abfragen von Antigravity weiter funktionieren.
- Die Installation bricht ab, wenn die ASAR-Integritätsprüfung von Electron aktiviert ist.

## Sicherheit

- Starten Sie Antigravity mit der Umgebungsvariable `AGY_I18N=off`, um das Sprachpaket vollständig zu überspringen.
- Jeder Fehler im Paket lässt die Oberfläche auf Englisch; er verhindert nie den Start von Antigravity.
- Eine Neuinstallation von Antigravity mit dem offiziellen Installationsprogramm stellt immer die ursprüngliche App wieder her.

## Fehlende Übersetzungen

Neue Antigravity-Versionen fügen neue Texte hinzu. So melden Sie diese:

1. Öffnen Sie Antigravity und besuchen Sie die Seiten, die englischen Text anzeigen.
2. Führen Sie `extract-strings.cmd` (nicht übersetzte Texte extrahieren, Windows) oder `node src/extract-strings.js` aus.
3. Hängen Sie die auf Ihrem Desktop erzeugte Datei `agy-missing-strings.json` an [ein Issue](https://github.com/AntigravityLanguagePack/AntigravityLanguagePack/issues/new?template=missing-translation.yml) an.
4. Fügen Sie einen Screenshot des nicht übersetzten Texts hinzu. Schneiden Sie vor dem Hochladen persönliche Informationen wie Name, E-Mail-Adresse, Profilbild, Unterhaltungstitel, Dateipfade und Projektnamen ab oder machen Sie sie unkenntlich.

Das Tool liest nur den lokalen UI-Cache und `app.asar` und ändert nichts.

## Entwicklung

```bash
npm install
npm test                                              # unit tests
ELECTRON_BIN=/path/to/electron node test/e2e/run.js   # end-to-end test in real Electron (needs xvfb)
PWSH=/path/to/pwsh bash test/e2e/ps-test.sh           # Windows install/update/uninstall flow
bash test/e2e/mac-test.sh                             # macOS install/update/uninstall flow
npm run release                                       # build release zips
```

Wenn Sie `version` in `package.json` erhöhen und nach `main` pushen, wird über GitHub Actions ein Release veröffentlicht.

## Einschränkungen

- Nur die Desktop-App. Die Antigravity IDE (VS-Code-Fork) wird noch nicht unterstützt.
- In neuen Antigravity-Versionen hinzugefügte Texte bleiben auf Englisch, bis das Wörterbuch aktualisiert wird.

## Lizenz

MIT
