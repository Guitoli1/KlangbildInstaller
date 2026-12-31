# Klangbild Installer

Installiert **alle Klangbild-Plugins auf einmal** – Audio Unit für Logic Pro und VST3,
für Apple Silicon und Intel.

## Installation (empfohlen): ein Befehl im Terminal

Programme → Dienstprogramme → **Terminal** öffnen, diese Zeile einfügen und Enter drücken:

```
curl -fsSL https://raw.githubusercontent.com/Guitoli1/KlangbildInstaller/main/install.sh | bash
```

Das lädt die aktuelle Version aller Plugins, ersetzt alte Versionen und macht sie macOS sofort bekannt –
kein `xattr`, keine Einzel-Downloads. Danach Logic Pro (neu) starten.

**Aktualisieren:** einfach denselben Befehl noch einmal ausführen.

**Eine Version zurück**, falls ein Update Ärger macht: derselbe Befehl mit `zurueck` am Ende.

```
curl -fsSL https://raw.githubusercontent.com/Guitoli1/KlangbildInstaller/main/install.sh | bash -s zurueck
```

Noch einmal ausgeführt, geht es eine weitere Version zurück. Statt `zurueck` geht auch eine bestimmte Version, zum Beispiel
`v2026.12.29.44` (alle stehen unter **Releases**). Eigene Presets, Sterne und Notizen bleiben erhalten. Plugins, die es in der
älteren Version noch nicht gab, bleiben, wie sie sind. Der normale Befehl ohne Zusatz bringt dich wieder auf die neueste Version.

## Alternative: Installer-Paket zum Doppelklicken

Unter **Releases** (rechts) `Klangbild-Installer.pkg` laden und öffnen.
Weil das Paket nicht bei Apple registriert ist, blockiert macOS es beim ersten Mal:
**Systemeinstellungen → Datenschutz & Sicherheit → ganz unten „Dennoch öffnen“**, dann durch den Installer klicken.

## Enthaltene Plugins

| Gitarre, Bass & Kanal | Mischen | Mastering |
|---|---|---|
| Klangbild Kalibrator | Klangbild EQ | Klangbild Band |
| Klangbild Drive | Klangbild Opto | Klangbild Pult |
| Klangbild Duo | Klangbild Bus | Klangbild Trio |
| Klangbild Box | Klangbild Platte | Klangbild Weite |
| Klangbild Raum | Klangbild Drums | Klangbild Limit |
| Klangbild Kanalzug | | Klangbild Lautheit |
| Klangbild Bass | | Klangbild Referenz |
| Klangbild Vibe | Klangbild Stimme | |
| Klangbild Feder | Klangbild Saal | |
| Klangbild Echo | Klangbild Doppler | |
| Klangbild Leslie | Klangbild Glut | |
| Klangbild Wah | Klangbild Anschlag | |
| Klangbild Fuzz | Klangbild Dynamik | |
| Klangbild Chorus | Klangbild Reiter | Klangbild Analyse |
| Klangbild Sustain | Klangbild Ducker | |
| Klangbild Phaser | Klangbild Samt | |
| Klangbild Gate | Klangbild Chor | |
| Klangbild Stimmer | | |
| Klangbild Takt | | |
| Klangbild Analog | | |
| Klangbild Oktave | | |
| Klangbild Harmonie | | |
| Klangbild Akustik | | |
| Klangbild Schwell | | |
| Klangbild Atlas | | |
| Klangbild Kompass | | |
| Klangbild Lupe | | |
| **Klangbild Orgel** (Instrument) | | |
| | | **Klangbild Master** (alle Mastering-Module in einem) |

**Für die Bühne:** Das Programm **Klangbild Kanalzug Live** (Ordner Programme) ist der Kanalzug ohne Logic, mit acht Szenen
für den MIDI-Fußschalter. Beim ersten Start unter *Options → Audio/MIDI Settings* das Audio-Interface wählen, den Fußschalter anhaken
und *Mute audio input* ausschalten.

Alle Plugins haben oben die Leiste **Meine Presets** (eigene Presets, auch zwischen Einzel-Plugin und Kanalzug-Modul).
Alle Oberflächen lassen sich an der unteren rechten Ecke von 50 % bis 150 % skalieren (sie öffnen nie größer als der Bildschirm).

Installiert wird in deinen Benutzer-Ordner:
`~/Library/Audio/Plug-Ins/Components` (AU) und `~/Library/Audio/Plug-Ins/VST3`. Das Live-Programm liegt in `/Applications` (oder `~/Applications`).

## Neue Version bauen

Tab **Actions** → **Alle Plugins bauen und veröffentlichen** → **Run workflow**.
Gebaut werden nur die Plugins, deren Repo sich seit dem letzten Release geändert hat; alle anderen kommen fertig aus dem letzten Release.
Wer das Häkchen **Alle Plugins neu bauen** setzt, bekommt alles frisch gebaut (dauert deutlich länger).
Welche Plugins dabei sind, steht in `plugins.json`.

## Deinstallieren

Im Finder ⇧⌘G → `~/Library/Audio/Plug-Ins/Components` bzw. `…/VST3` öffnen und die
„Klangbild …“-Dateien in den Papierkorb legen.
