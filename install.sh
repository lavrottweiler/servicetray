#!/bin/bash
set -e

LOG_FILE="$(dirname "$0")/install.log"
echo "=== Service Tray Installation Log ===" > "$LOG_FILE"

echo "=== Installing Service Tray dependencies ==="

# ----------------------------
# Create and activate virtual environment
# ----------------------------
VENV_DIR="$(dirname "$0")/venv"
echo "Creating virtual environment in $VENV_DIR..."
python3 -m venv "$VENV_DIR"
source "$VENV_DIR/bin/activate"

# ----------------------------
# Install system dependencies
# ----------------------------
if command -v apt >/dev/null 2>&1; then
    echo "Detected Debian/Ubuntu"
    sudo apt update
    sudo apt install -y python3-gi gir1.2-appindicator3-0.1 \
                        libcairo2-dev libgirepository-1.0-dev \
                        gobject-introspection pkg-config python3-dev python3-pip python3-venv
    echo "Installed packages via apt: $installed" >> "$LOG_FILE"
elif command -v pacman >/dev/null 2>&1; then
    echo "Detected Arch/Manjaro"
    sudo pacman -Syu --noconfirm python-gobject libappindicator-gtk3 python-pip python-virtualenv
elif command -v dnf >/dev/null 2>&1; then
    echo "Detected Fedora"
    sudo dnf install -y python3-gobject libappindicator-gtk3 python3-pip python3-virtualenv
else
    echo "Unsupported distro. Please install dependencies manually."
    exit 1
fi

# ----------------------------
# Install Python dependencies in venv
# ----------------------------
echo "Installing Python dependencies in virtual environment..."
pip install pycairo PyGObject

# ----------------------------
# Make script executable
# ----------------------------
chmod +x "$(dirname "$0")/service-tray.py"

# ----------------------------
# Setup icons directory
# ----------------------------
ICON_DIR="$(dirname "$0")/icons"
DEFAULT_ICON_DIR="$(dirname "$0")/default_icons"
mkdir -p "$ICON_DIR"
cp -n "$DEFAULT_ICON_DIR"/* "$ICON_DIR"/ 2>/dev/null || true

# ----------------------------
# Add to PATH
# ----------------------------
echo "Adding service-tray to system PATH..."
SCRIPT_PATH="$(realpath "$(dirname "$0")/service-tray.py")"
BIN_LINK="/usr/local/bin/service-tray"

# Create wrapper script for venv execution
WRAPPER_SCRIPT="$(dirname "$0")/service-tray-wrapper"
cat > "$WRAPPER_SCRIPT" << 'EOL'
#!/bin/bash
SCRIPT_DIR="$(dirname "$(realpath "$0")")"
VENV_DIR="$SCRIPT_DIR/venv"
source "$VENV_DIR/bin/activate"
exec "$SCRIPT_DIR/service-tray.py" "$@"
EOL

chmod +x "$WRAPPER_SCRIPT"

# Remove existing link if it exists
sudo rm -f "$BIN_LINK"

# Create new symbolic link to wrapper script
sudo ln -s "$(realpath "$WRAPPER_SCRIPT")" "$BIN_LINK"
echo "Created symbolic link: $BIN_LINK -> $(realpath "$WRAPPER_SCRIPT")" >> "$LOG_FILE"

# ----------------------------
# Setup autostart
# ----------------------------
AUTOSTART_DIR="$HOME/.config/autostart"
mkdir -p "$AUTOSTART_DIR"

DESKTOP_FILE="$AUTOSTART_DIR/service-tray.desktop"

cat > "$DESKTOP_FILE" <<EOL
[Desktop Entry]
Type=Application
Name=Service Tray
Comment=Tray application to monitor and control systemd services
Exec=service-tray
Icon=$(realpath "$ICON_DIR/green.png")
Terminal=false
EOL
echo "Created autostart desktop entry: $DESKTOP_FILE" >> "$LOG_FILE"

# ----------------------------
# Launch Service Tray immediately
# ----------------------------
echo "Starting Service Tray..."
nohup service-tray >/dev/null 2>&1 &

echo "✅ Installation complete!"
echo "Service Tray is now running and will start automatically at login."
echo "Virtual environment created in: $VENV_DIR"
echo "You can now run 'service-tray' from anywhere in the terminal."