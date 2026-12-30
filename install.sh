#!/bin/bash
# Klangbild – alle Plugins installieren (Audio Unit + VST3)
# Neueste Version, im Terminal:
#   curl -fsSL https://raw.githubusercontent.com/Guitoli1/KlangbildInstaller/main/install.sh | bash
# Eine Version zurück, falls ein Update Ärger macht (mehrmals = jedes Mal eine weiter zurück):
#   curl -fsSL https://raw.githubusercontent.com/Guitoli1/KlangbildInstaller/main/install.sh | bash -s zurueck
# Eine bestimmte Version:
#   curl -fsSL https://raw.githubusercontent.com/Guitoli1/KlangbildInstaller/main/install.sh | bash -s v2026.12.29.44
set -euo pipefail

REPO="Guitoli1/KlangbildInstaller"
RELEASES="https://github.com/$REPO/releases"
AU_DIR="$HOME/Library/Audio/Plug-Ins/Components"
VST3_DIR="$HOME/Library/Audio/Plug-Ins/VST3"
MERKER="$HOME/Library/Application Support/Klangbild/Version.txt"   # welche Version zuletzt installiert wurde

fehler() { echo "❌ $1" >&2; echo "   Es wurde nichts verändert." >&2; exit 1; }

# Alle Versionen, neueste zuerst. Die letzte Zahl zählt durch, danach wird sortiert
versionen() {
    curl -fsSL "https://api.github.com/repos/$REPO/releases?per_page=100" \
        | grep -o '"tag_name": *"v[0-9.]*"' | sed 's/.*"\(v[0-9.]*\)"/\1/' | sort -t. -k4,4nr
}

neueste() {
    local ziel
    ziel="$(curl -fsSL -o /dev/null -w '%{url_effective}' "$RELEASES/latest")" || return 1
    case "$ziel" in */tag/v*) echo "${ziel##*/tag/}" ;; *) return 1 ;; esac
}

# Alles in einer Funktion: Bricht der Download dieses Skripts ab, läuft nichts Halbes los
main() {
    local wunsch="${1:-}" jetzt="" version="" liste="" nr v
    [ -f "$MERKER" ] && jetzt="$(head -n 1 "$MERKER" | tr -d '[:space:]')"

    case "$wunsch" in
        "")
            version="$(neueste || true)"
            ;;
        zurueck|zurück)
            liste="$(versionen || true)"
            [ -n "$liste" ] || fehler "Die Liste der Versionen ist gerade nicht erreichbar. Bitte später noch einmal versuchen."
            if [ -z "$jetzt" ]; then
                jetzt="$(echo "$liste" | sed -n 1p)"
                echo "ℹ️  Welche Version installiert ist, steht noch nirgends. Ich gehe von der neuesten aus ($jetzt)."
            fi
            nr="${jetzt##*.}"
            for v in $liste; do
                if [ "${v##*.}" -lt "$nr" ]; then version="$v"; break; fi
            done
            [ -n "$version" ] || fehler "Vor $jetzt gibt es keine ältere Version."
            echo "↩️  Zurück von $jetzt auf $version"
            ;;
        v[0-9]*|[0-9]*)
            version="v${wunsch#v}"
            ;;
        *)
            fehler "„${wunsch}“ kenne ich nicht. Möglich sind: zurueck oder eine Version wie v2026.12.29.44"
            ;;
    esac

    local url="$RELEASES/latest/download/Klangbild-Plugins.zip"
    [ -n "$version" ] && url="$RELEASES/download/$version/Klangbild-Plugins.zip"

    TMP="$(mktemp -d)"
    trap 'rm -rf "$TMP"' EXIT

    echo "🎛  Klangbild ${version:-(neueste Version)} – Plugins werden geladen …"
    curl -fL --progress-bar "$url" -o "$TMP/plugins.zip" || fehler "Der Download hat nicht geklappt. Gibt es die Version ${version:-} und steht die Internetverbindung?"

    echo "📦 Entpacken …"
    ditto -x -k "$TMP/plugins.zip" "$TMP/payload" || fehler "Die geladene Datei ist beschädigt. Bitte noch einmal versuchen."
    ls -d "$TMP/payload/Components/"*.component > /dev/null 2>&1 || fehler "In der geladenen Datei sind keine Plugins."

    if pgrep -xq "Logic Pro X" || pgrep -xq "Logic Pro"; then
        echo "⚠️  Logic Pro läuft gerade – bitte nach der Installation neu starten."
    fi

    mkdir -p "$AU_DIR" "$VST3_DIR"
    local count=0 src name
    for src in "$TMP/payload/Components/"*.component; do
        name="$(basename "$src")"
        rm -rf "$AU_DIR/$name"
        ditto "$src" "$AU_DIR/$name"
        xattr -dr com.apple.quarantine "$AU_DIR/$name" 2>/dev/null || true
        echo "   ✓ $name"
        count=$((count + 1))
    done
    for src in "$TMP/payload/VST3/"*.vst3; do
        name="$(basename "$src")"
        rm -rf "$VST3_DIR/$name"
        ditto "$src" "$VST3_DIR/$name"
        xattr -dr com.apple.quarantine "$VST3_DIR/$name" 2>/dev/null || true
    done

    # Bühnen-App: „Klangbild Kanalzug Live“
    local apps=0 APP_DIR
    if [ -d "$TMP/payload/Apps" ]; then
        APP_DIR="/Applications"
        [ -w "$APP_DIR" ] || APP_DIR="$HOME/Applications"
        mkdir -p "$APP_DIR"
        for src in "$TMP/payload/Apps/"*.app; do
            name="$(basename "$src")"
            rm -rf "$APP_DIR/$name"
            ditto "$src" "$APP_DIR/$name"
            xattr -dr com.apple.quarantine "$APP_DIR/$name" 2>/dev/null || true
            echo "   ✓ $name (Programm, liegt in ${APP_DIR})"
            apps=$((apps + 1))
        done
    fi

    # Merken, was jetzt installiert ist – davon geht „zurueck“ aus
    mkdir -p "$(dirname "$MERKER")"
    if [ -n "$version" ]; then echo "$version" > "$MERKER"; else rm -f "$MERKER"; fi

    # macOS die neuen Audio Units sofort bekannt machen
    killall -9 AudioComponentRegistrar 2>/dev/null || true

    # Ältere Versionen kennen neuere Plugins nicht – die bleiben, wie sie sind
    local uebrig=0
    for src in "$AU_DIR/Klangbild "*.component; do
        [ -d "$TMP/payload/Components/$(basename "$src")" ] || uebrig=$((uebrig + 1))
    done

    echo
    echo "✅ Fertig: $count Klangbild-Plugins installiert (Audio Unit + VST3)${version:+, Version $version}."
    if [ "$apps" -gt 0 ]; then echo "   Für die Bühne: „Klangbild Kanalzug Live“ im Ordner Programme."; fi
    if [ "$uebrig" -eq 1 ]; then echo "   Ein neueres Plugin gab es in dieser Version noch nicht, es bleibt unverändert."; fi
    if [ "$uebrig" -gt 1 ]; then echo "   $uebrig neuere Plugins gab es in dieser Version noch nicht, sie bleiben unverändert."; fi
    if [ -n "$wunsch" ]; then echo "   Wieder auf die neueste Version: denselben Befehl ohne „${wunsch}“ am Ende ausführen."; fi
    echo "   Logic Pro (neu) starten → Audio Units → Klangbild."
}

main "$@"
