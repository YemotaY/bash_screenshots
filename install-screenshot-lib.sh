#!/bin/bash

# Installationsskript für die reine Bash Screenshot Bibliothek

echo "Installiere Pure Bash Screenshot Bibliothek..."

# Prüfe auf root Rechte
if [[ $EUID -eq 0 ]]; then
   echo "Dieses Skript sollte nicht als root ausgeführt werden" 
   exit 1
fi

# Installiere benötigte Pakete (nur essentials)
echo "Installiere benötigte Pakete..."
sudo pacman -S --needed imagemagick xorg-xwininfo xorg-xprop xdotool

# Erstelle Verzeichnis für die Bibliothek
mkdir -p ~/bin

# Kopiere die Bibliothek
cp screenshot-lib.sh ~/bin/screenshot-lib
chmod +x ~/bin/screenshot-lib

# Füge ~/bin zum PATH hinzu, falls noch nicht geschehen
if ! grep -q "export PATH=.*~/bin" ~/.bashrc; then
    echo 'export PATH="$HOME/bin:$PATH"' >> ~/.bashrc
    echo "PATH in ~/.bashrc aktualisiert"
fi

# Erstelle Desktop Entry für einfachere Nutzung
mkdir -p ~/.local/share/applications
cat > ~/.local/share/applications/screenshot-lib.desktop << EOF
[Desktop Entry]
Version=1.0
Type=Application
Name=Screenshot Tool
Comment=Pure Bash Screenshot Library
Exec=screenshot-lib --interactive
Icon=camera-photo
Categories=Graphics;
Terminal=true
EOF

echo ""
echo "Installation abgeschlossen!"
echo ""
echo "Verwendung:"
echo "  screenshot-lib --area        # Bereichs-Screenshot"
echo "  screenshot-lib --full        # Vollbild-Screenshot" 
echo "  screenshot-lib --window      # Fenster-Screenshot"
echo "  screenshot-lib --interactive # Interaktiver Modus"
echo "  screenshot-lib --config      # Konfiguration anzeigen"
echo ""
echo "Oder starte mit: screenshot-lib (ohne Parameter für interaktiven Modus)"