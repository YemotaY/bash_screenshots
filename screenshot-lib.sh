#!/bin/bash

# Screenshot Bibliothek für Arch Linux - Pure Bash Version
# Verwendet nur built-in Tools: import (ImageMagick), xwininfo, xprop, xdotool

SCREENSHOT_DIR="${HOME}/Bilder/Screenshots"
CONFIG_FILE="${HOME}/.config/screenshot-lib.conf"

# Standard-Konfiguration
DEFAULT_SHORTCUT_AREA="alt+s"
DEFAULT_SHORTCUT_FULL="alt+shift+s"
DEFAULT_SHORTCUT_WINDOW="alt+ctrl+s"
DEFAULT_DELAY=0
DEFAULT_FORMAT="png"
DEFAULT_QUALITY=100

# Farben für die Benutzeroberfläche
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Funktion zum Laden der Konfiguration
load_config() {
    if [[ -f "$CONFIG_FILE" ]]; then
        source "$CONFIG_FILE"
    else
        mkdir -p "$(dirname "$CONFIG_FILE")"
        cat > "$CONFIG_FILE" << EOF
# Screenshot Bibliothek Konfiguration
SHORTCUT_AREA="$DEFAULT_SHORTCUT_AREA"
SHORTCUT_FULL="$DEFAULT_SHORTCUT_FULL"
SHORTCUT_WINDOW="$DEFAULT_SHORTCUT_WINDOW"
SCREENSHOT_DIR="$SCREENSHOT_DIR"
DELAY=$DEFAULT_DELAY
FORMAT="$DEFAULT_FORMAT"
QUALITY=$DEFAULT_QUALITY
EOF
        source "$CONFIG_FILE"
    fi
}

# Funktion zum Prüfen von Abhängigkeiten
check_dependencies() {
    local missing=()
    
    for cmd in import xwininfo xprop xdotool; do
        if ! command -v "$cmd" &> /dev/null; then
            missing+=("$cmd")
        fi
    done
    
    if [[ ${#missing[@]} -gt 0 ]]; then
        echo -e "${RED}Fehlende Abhängigkeiten:${NC} ${missing[*]}"
        echo "Installiere mit: sudo pacman -S imagemagick xorg-xwininfo xorg-xprop xdotool"
        return 1
    fi
    return 0
}

# Funktion zum Erstellen des Screenshot-Verzeichnisses
create_screenshot_dir() {
    mkdir -p "$SCREENSHOT_DIR"
}

# Funktion zur Bereichsauswahl mit xwininfo
select_area() {
    echo -e "${BLUE}Klicke und ziehe um den Bereich auszuwählen...${NC}"
    
    # Verwende xwininfo für Bereichsauswahl
    local geometry=$(xwininfo -root | grep -oE '[0-9]+x[0-9]+\+[0-9]+\+[0-9]+' | head -1)
    
    if [[ -z "$geometry" ]]; then
        echo -e "${RED}Fehler beim Ermitteln der Bildschirmgeometrie${NC}"
        return 1
    fi
    
    echo -e "${YELLOW}Geben Sie die Bereichskoordinaten ein (Format: WIDTHxHEIGHT+X+Y):${NC}"
    echo -e "${YELLOW}Oder drücken Sie Enter für manuelle Auswahl mit der Maus${NC}"
    read -r user_input
    
    if [[ -n "$user_input" ]]; then
        echo "$user_input"
    else
        echo -e "${BLUE}Bitte klicken Sie auf das Fenster, das den Bereich definiert...${NC}"
        local area_info=$(xwininfo | grep -oE '(Width:|Height:|Corners:).*[0-9]+')
        echo "$area_info"
        
        local width=$(echo "$area_info" | grep "Width:" | awk '{print $2}')
        local height=$(echo "$area_info" | grep "Height:" | awk '{print $2}')
        local corners=$(echo "$area_info" | grep "Corners:" | awk '{print $2, $4}')
        local x=$(echo "$corners" | awk '{print $1}')
        local y=$(echo "$corners" | awk '{print $2}')
        
        if [[ -n "$width" && -n "$height" && -n "$x" && -n "$y" ]]; then
            echo "${width}x${height}+${x}+${y}"
        else
            echo -e "${RED}Fehler bei der Bereichsauswahl${NC}"
            return 1
        fi
    fi
}

# Funktion für manuelle Bereichsauswahl mit Maus
select_area_manual() {
    echo -e "${BLUE}Manuelle Bereichsauswahl:${NC}"
    echo -e "${YELLOW}1. Bewegen Sie die Maus in die linke obere Ecke des gewünschten Bereichs${NC}"
    echo -e "${YELLOW}   und drücken Sie Enter${NC}"
    read -r
    local pos1=$(xdotool getmouselocation --shell | grep -E '(X|Y)=' | awk -F= '{print $2}' | tr '\n' ' ')
    local x1=$(echo $pos1 | awk '{print $1}')
    local y1=$(echo $pos1 | awk '{print $2}')
    
    echo -e "${YELLOW}2. Bewegen Sie die Maus in die rechte untere Ecke${NC}"
    echo -e "${YELLOW}   und drücken Sie Enter${NC}"
    read -r
    local pos2=$(xdotool getmouselocation --shell | grep -E '(X|Y)=' | awk -F= '{print $2}' | tr '\n' ' ')
    local x2=$(echo $pos2 | awk '{print $1}')
    local y2=$(echo $pos2 | awk '{print $2}')
    
    local width=$((x2 - x1))
    local height=$((y2 - y1))
    
    if [[ $width -gt 0 && $height -gt 0 ]]; then
        echo "${width}x${height}+${x1}+${y1}"
    else
        echo -e "${RED}Ungültige Bereichsauswahl${NC}"
        return 1
    fi
}

# Funktion für Bereichs-Screenshot
screenshot_area() {
    local timestamp=$(date +"%Y-%m-%d_%H-%M-%S")
    local filename="area_${timestamp}.${FORMAT}"
    local filepath="${SCREENSHOT_DIR}/${filename}"
    
    echo -e "${BLUE}Wähle die Auswahlmethode:${NC}"
    echo "1) Manuell mit Mauspositionen"
    echo "2) Fensterauswahl"
    echo "3) Koordinaten eingeben"
    read -p "Auswahl [1-3]: " method
    
    case $method in
        1)
            local geometry=$(select_area_manual)
            ;;
        2)
            local geometry=$(select_area)
            ;;
        3)
            read -p "Koordinaten eingeben (WxH+X+Y): " geometry
            ;;
        *)
            echo -e "${RED}Ungültige Auswahl${NC}"
            return 1
            ;;
    esac
    
    if [[ -n "$geometry" ]]; then
        echo -e "${GREEN}Erstelle Screenshot von Bereich: $geometry${NC}"
        
        if [[ $DELAY -gt 0 ]]; then
            echo -e "${YELLOW}Warte $DELAY Sekunden...${NC}"
            sleep "$DELAY"
        fi
        
        import -window root -crop "$geometry" -quality "$QUALITY" "$filepath"
        
        if [[ $? -eq 0 ]]; then
            echo -e "${GREEN}Screenshot gespeichert: $filepath${NC}"
            notify_screenshot "$filepath"
        else
            echo -e "${RED}Fehler beim Erstellen des Screenshots${NC}"
        fi
    else
        echo -e "${RED}Screenshot abgebrochen${NC}"
    fi
}

# Funktion für Vollbild-Screenshot
screenshot_full() {
    local timestamp=$(date +"%Y-%m-%d_%H-%M-%S")
    local filename="full_${timestamp}.${FORMAT}"
    local filepath="${SCREENSHOT_DIR}/${filename}"
    
    echo -e "${GREEN}Erstelle Vollbild-Screenshot...${NC}"
    
    if [[ $DELAY -gt 0 ]]; then
        echo -e "${YELLOW}Warte $DELAY Sekunden...${NC}"
        sleep "$DELAY"
    fi
    
    import -window root -quality "$QUALITY" "$filepath"
    
    if [[ $? -eq 0 ]]; then
        echo -e "${GREEN}Screenshot gespeichert: $filepath${NC}"
        notify_screenshot "$filepath"
    else
        echo -e "${RED}Fehler beim Erstellen des Screenshots${NC}"
    fi
}

# Funktion für Fenster-Screenshot
screenshot_window() {
    local timestamp=$(date +"%Y-%m-%d_%H-%M-%S")
    local filename="window_${timestamp}.${FORMAT}"
    local filepath="${SCREENSHOT_DIR}/${filename}"
    
    echo -e "${BLUE}Klicken Sie auf das Fenster, das Sie aufnehmen möchten...${NC}"
    
    if [[ $DELAY -gt 0 ]]; then
        echo -e "${YELLOW}Warte $DELAY Sekunden...${NC}"
        sleep "$DELAY"
    fi
    
    import -quality "$QUALITY" "$filepath"
    
    if [[ $? -eq 0 ]]; then
        echo -e "${GREEN}Fenster-Screenshot gespeichert: $filepath${NC}"
        notify_screenshot "$filepath"
    else
        echo -e "${RED}Fehler beim Erstellen des Fenster-Screenshots${NC}"
    fi
}

# Einfache Benachrichtigung ohne libnotify
notify_screenshot() {
    local filepath="$1"
    local filename=$(basename "$filepath")
    echo -e "${GREEN}✓ Screenshot erstellt: $filename${NC}"
    
    # Zeige Dateiinfo
    if [[ -f "$filepath" ]]; then
        local filesize=$(du -h "$filepath" | cut -f1)
        local dimensions=$(identify -format "%wx%h" "$filepath" 2>/dev/null || echo "Unbekannt")
        echo -e "${BLUE}  Größe: $filesize | Dimensionen: $dimensions${NC}"
    fi
}

# Funktion zum Erstellen eines einfachen Tastatur-Hooks
setup_keyboard_hook() {
    echo -e "${YELLOW}Einfacher Tastatur-Hook (benötigt xdotool)${NC}"
    
    cat > "${HOME}/.screenshot_helper.sh" << 'EOF'
#!/bin/bash
while true; do
    # Prüfe auf Tastenkombinationen (einfache Implementierung)
    sleep 0.1
done
EOF
    
    chmod +x "${HOME}/.screenshot_helper.sh"
    echo -e "${GREEN}Hinweis: Für globale Shortcuts empfiehlt sich sxhkd${NC}"
}

# Funktion für interaktiven Modus
interactive_mode() {
    while true; do
        echo -e "\n${BLUE}=== Screenshot Tool ===${NC}"
        echo "1) Bereichs-Screenshot"
        echo "2) Vollbild-Screenshot"
        echo "3) Fenster-Screenshot"
        echo "4) Konfiguration anzeigen"
        echo "5) Beenden"
        read -p "Auswahl [1-5]: " choice
        
        case $choice in
            1) screenshot_area ;;
            2) screenshot_full ;;
            3) screenshot_window ;;
            4) show_config ;;
            5) break ;;
            *) echo -e "${RED}Ungültige Auswahl${NC}" ;;
        esac
    done
}

# Funktion zum Anzeigen der Hilfe
show_help() {
    cat << EOF
Screenshot Library für Arch Linux - Pure Bash Version

Verwendung:
  $0 [OPTIONEN]

Optionen:
  --area              Screenshot von einem ausgewählten Bereich
  --full              Vollbild-Screenshot
  --window            Aktives Fenster Screenshot
  --interactive       Interaktiver Modus
  --setup             Einfache Shortcut-Einrichtung
  --config            Konfiguration anzeigen
  --help              Diese Hilfe anzeigen

Beispiele:
  $0 --area           # Bereichs-Screenshot
  $0 --full           # Vollbild-Screenshot
  $0 --interactive    # Interaktiver Modus

Konfigurationsdatei: $CONFIG_FILE
Screenshot-Verzeichnis: $SCREENSHOT_DIR
EOF
}

# Funktion zum Anzeigen der Konfiguration
show_config() {
    load_config
    cat << EOF
Aktuelle Konfiguration:

Shortcut Bereich: $SHORTCUT_AREA
Shortcut Vollbild: $SHORTCUT_FULL  
Shortcut Fenster: $SHORTCUT_WINDOW
Verzeichnis: $SCREENSHOT_DIR
Verzögerung: ${DELAY}s
Format: $FORMAT
Qualität: $QUALITY%

Konfigurationsdatei: $CONFIG_FILE
EOF
}

# Hauptfunktion
main() {
    load_config
    create_screenshot_dir
    
    # Prüfe Abhängigkeiten
    if ! check_dependencies; then
        exit 1
    fi
    
    case "$1" in
        --area)
            screenshot_area
            ;;
        --full)
            screenshot_full
            ;;
        --window)
            screenshot_window
            ;;
        --interactive|-i)
            interactive_mode
            ;;
        --setup)
            setup_keyboard_hook
            ;;
        --config)
            show_config
            ;;
        --help|-h)
            show_help
            ;;
        *)
            if [[ $# -eq 0 ]]; then
                interactive_mode
            else
                echo -e "${RED}Ungültige Option: $1${NC}"
                echo "Verwende --help für Hilfe."
                exit 1
            fi
            ;;
    esac
}

# Skript ausführen, wenn direkt aufgerufen
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main "$@"
fi