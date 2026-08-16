# Screenshot Library - Pure Bash Version

Eine reine Bash-Screenshot-Bibliothek für Arch Linux ohne Fremdbibliotheken. Features :
```FEATURES 
    Bereichs-Screenshot - Beliebige Bildschirmbereiche aufnehmen
    Vollbild-Screenshot - Gesamten Bildschirm erfassen
    Fenster-Screenshot - Einzelne Fenster aufnehmen
    Mehrere Auswahlmethoden - Manuell, Fensterauswahl oder Koordinaten
    Konfigurierbar - Qualität, Format, Verzögerung anpassbar
    Interaktiver Modus - Benutzerfreundliches Menü
    Keine Abhängigkeiten - Nur Bash und Standard-X11-Tools
```
## Installation

Automatische Installation
```bash

chmod +x install-pure-screenshot.sh
./install-pure-screenshot.sh

Manuelle Installation
bash

# Abhängigkeiten installieren
sudo pacman -S imagemagick xorg-xwininfo xorg-xprop xdotool

# Bibliothek kopieren
mkdir -p ~/bin
cp screenshot-lib.sh ~/bin/screenshot-lib
chmod +x ~/bin/screenshot-lib

# PATH hinzufügen (in ~/.bashrc)
echo 'export PATH="$HOME/bin:$PATH"' >> ~/.bashrc
source ~/.bashrc
```

## Verwendung
Interaktiver Modus (Empfohlen)
```bash

screenshot-lib
# oder
screenshot-lib --interactive

Direkte Befehle
bash

# Bereichs-Screenshot
screenshot-lib --area

# Vollbild-Screenshot  
screenshot-lib --full

# Fenster-Screenshot
screenshot-lib --window

# Konfiguration anzeigen
screenshot-lib --config

# Hilfe anzeigen
screenshot-lib --help
```

## Bereichsauswahl Methoden
```
1. Manuell mit Mauspositionen
    Schritt 1: Maus in linke obere Ecke bewegen → Enter drücken
    Schritt 2: Maus in rechte untere Ecke bewegen → Enter drücken
    ⚠️ Wichtig: Nur Enter drücken, nicht klicken!
```
```
2. Fensterauswahl
    Einfach auf das gewünschte Fenster klicken
    Das gesamte Fenster wird erfasst
```
```
3. Koordinaten eingeben
    Format: BREITExHÖHE+X+Y
    Beispiel: 800x600+100+50 für 800×600 Pixel bei Position X=100, Y=50
```
## Konfiguration

Die Konfigurationsdatei wird automatisch erstellt unter:
```
~/.config/screenshot-lib.conf
```
Anpassbare Einstellungen:
```bash

# Tastenkürzel (für zukünftige Erweiterungen)
SHORTCUT_AREA="alt+s"
SHORTCUT_FULL="alt+shift+s" 
SHORTCUT_WINDOW="alt+ctrl+s"

# Screenshot-Einstellungen
SCREENSHOT_DIR="$HOME/Bilder/Screenshots"
DELAY=0                    # Verzögerung in Sekunden
FORMAT="png"              # Dateiformat (png, jpg, etc.)
QUALITY=100               # Qualität (1-100)
```
```
Dateien

screenshot-lib.sh - Hauptbibliothek
install-pure-screenshot.sh - Installationsskript
~/.config/screenshot-lib.conf - Konfigurationsdatei
~/Bilder/Screenshots/ - Screenshot-Verzeichnis
```

## Troubleshooting

"Kommando nicht gefunden"
```bash

# PATH neu laden
source ~/.bashrc

# Oder direkt ausführen
~/bin/screenshot-lib --interactive
```

Fehlende Abhängigkeiten
```bash

sudo pacman -S imagemagick xorg-xwininfo xorg-xprop xdotool
```

Screenshot funktioniert nicht
```
Stelle sicher, dass ImageMagick korrekt installiert ist
Prüfe die X11-Berechtigungen
Teste mit import -window root test.png
```
## Beispiele
Schneller Bereichs-Screenshot
```bash

screenshot-lib --area
# → Wähle Methode 1 (Manuell)
# → Erste Ecke: Maus positionieren, Enter
# → Zweite Ecke: Maus positionieren, Enter

Vollbild mit Verzögerung

    Konfiguration bearbeiten: DELAY=5

    Ausführen: screenshot-lib --full
```
Fenster direkt aufnehmen
```bash

screenshot-lib --window
# → Auf gewünschtes Fenster klicken

Technische Details

Verwendete Tools:

    import (ImageMagick) - Screenshot-Aufnahme

    xwininfo - Fensterinformationen

    xprop - Fenstereigenschaften

    xdotool - Mauspositionen
```
Unterstützte Formate: PNG, JPG, GIF, BMP, TIFF

## Lizenz

MIT - Mach damit was du willst.

## Beitragen

Fehler melden oder Verbesserungsvorschläge sind willkommen!
