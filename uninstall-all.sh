#!/bin/bash
set -e

echo "=== Complete uninstallation of Service Tray ==="

# Run remove-autostart.sh first
"$(dirname "$0")/remove-autostart.sh"

# Remove virtual environment
VENV_DIR="$(dirname "$0")/venv"
if [ -d "$VENV_DIR" ]; then
    rm -rf "$VENV_DIR"
    echo "Removed virtual environment: $VENV_DIR"
else
    echo "No virtual environment found."
fi

echo "✅ Complete uninstallation finished!"
echo "All Service Tray files and dependencies have been removed."