#!/bin/bash
set -e

echo "=== Removing Service Tray autostart and PATH entry ==="

# Remove autostart entry
AUTOSTART_DIR="$HOME/.config/autostart"
DESKTOP_FILE="$AUTOSTART_DIR/service-tray.desktop"

if [ -f "$DESKTOP_FILE" ]; then
    rm "$DESKTOP_FILE"
    echo "Removed autostart entry."
else
    echo "No autostart entry found."
fi

# Remove PATH symbolic link
BIN_LINK="/usr/local/bin/service-tray"
if [ -L "$BIN_LINK" ]; then
    sudo rm "$BIN_LINK"
    echo "Removed PATH symbolic link: $BIN_LINK"
else
    echo "No PATH symbolic link found."
fi

# Remove wrapper script
WRAPPER_SCRIPT="$(dirname "$0")/service-tray-wrapper"
if [ -f "$WRAPPER_SCRIPT" ]; then
    rm "$WRAPPER_SCRIPT"
    echo "Removed wrapper script: $WRAPPER_SCRIPT"
fi

echo "✅ Service Tray autostart and PATH entry removed successfully. Virtual environment and application files remain intact."