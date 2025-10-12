#!/bin/bash
set -e

# ============================================================
# Service Tray Installer (Safe venv-based installation)
# ============================================================

SCRIPT_DIR="$(dirname "$(realpath "$0")")"
LOG_FILE="$SCRIPT_DIR/install.log"
VENV_DIR="$SCRIPT_DIR/venv"
REQUIREMENTS_FILE="$SCRIPT_DIR/requirements.txt"
DEPENDENCIES_FILE="$SCRIPT_DIR/dependencies.txt"
ICON_DIR="$SCRIPT_DIR/icons"
DEFAULT_ICON_DIR="$SCRIPT_DIR/default_icons"
WRAPPER_SCRIPT="$SCRIPT_DIR/service-tray-wrapper"
SERVICE_TRAY_SCRIPT="$SCRIPT_DIR/service-tray.py"
BIN_LINK="/usr/local/bin/service-tray"
AUTOSTART_DIR="$HOME/.config/autostart"
DESKTOP_FILE="$AUTOSTART_DIR/service-tray.desktop"

echo "=== Service Tray Installation Log ===" > "$LOG_FILE"
echo "Starting installation..." | tee -a "$LOG_FILE"

# ============================================================
# 1. Install system dependencies (minimal system changes)
# ============================================================
echo "Installing required system dependencies..."

if command -v apt >/dev/null 2>&1; then
    echo "Detected Debian/Ubuntu system" | tee -a "$LOG_FILE"
    sudo apt update -y
    
    # Install minimal Python environment first
    sudo apt install -y python3 python3-venv python3-pip >> "$LOG_FILE" 2>&1
    
    # Install GTK/GObject dependencies if available in dependencies.txt
    if [ -f "$DEPENDENCIES_FILE" ]; then
        echo "Installing system packages from dependencies.txt..." | tee -a "$LOG_FILE"
        sudo apt install -y $(cat "$DEPENDENCIES_FILE") >> "$LOG_FILE" 2>&1
    else
        echo "Installing essential GTK/GObject packages..." | tee -a "$LOG_FILE"
        sudo apt install -y python3-gi gir1.2-appindicator3-0.1 \
                            libcairo2-dev libgirepository-1.0-dev \
                            gobject-introspection pkg-config python3-dev >> "$LOG_FILE" 2>&1
    fi
    
elif command -v dnf >/dev/null 2>&1; then
    echo "Detected Fedora/RHEL system" | tee -a "$LOG_FILE"
    sudo dnf install -y python3 python3-virtualenv python3-pip python3-devel \
                        python3-gobject libappindicator-gtk3 >> "$LOG_FILE" 2>&1
    
elif command -v pacman >/dev/null 2>&1; then
    echo "Detected Arch/Manjaro system" | tee -a "$LOG_FILE"
    sudo pacman -Sy --noconfirm python python-pip python-virtualenv \
                                python-gobject libappindicator-gtk3 >> "$LOG_FILE" 2>&1
else
    echo "⚠️ Unsupported distro. Please ensure Python 3.8+ and GTK/GObject are installed manually." | tee -a "$LOG_FILE"
    exit 1
fi

# ============================================================
# 2. Create Python virtual environment (isolation)
# ============================================================
echo "Creating isolated virtual environment..." | tee -a "$LOG_FILE"
python3 -m venv "$VENV_DIR"
source "$VENV_DIR/bin/activate"

# ============================================================
# 3. Upgrade pip & core tooling
# ============================================================
echo "Upgrading pip, setuptools, and wheel..." | tee -a "$LOG_FILE"
pip install --upgrade pip setuptools wheel >> "$LOG_FILE" 2>&1

# ============================================================
# 4. Install Python dependencies into venv (isolation)
# ============================================================
if [ -f "$REQUIREMENTS_FILE" ]; then
    echo "Installing Python dependencies from requirements.txt..." | tee -a "$LOG_FILE"
    pip install -r "$REQUIREMENTS_FILE" >> "$LOG_FILE" 2>&1
else
    echo "requirements.txt not found. Installing fallback packages..." | tee -a "$LOG_FILE"
    pip install pycairo PyGObject >> "$LOG_FILE" 2>&1
fi

echo "Installed Python packages:" >> "$LOG_FILE"
pip freeze >> "$LOG_FILE"

# ============================================================
# 5. Ensure script is executable
# ============================================================
chmod +x "$SERVICE_TRAY_SCRIPT"

# ============================================================
# 6. Setup icons directory
# ============================================================
mkdir -p "$ICON_DIR"
cp -n "$DEFAULT_ICON_DIR"/* "$ICON_DIR"/ 2>/dev/null || true

# ============================================================
# 7. Create wrapper script to run inside venv
# ============================================================
echo "Creating wrapper script..."
cat > "$WRAPPER_SCRIPT" << 'EOL'
#!/bin/bash
SCRIPT_DIR="$(dirname "$(realpath "$0")")"
VENV_DIR="$SCRIPT_DIR/venv"
source "$VENV_DIR/bin/activate"
exec "$SCRIPT_DIR/service-tray.py" "$@"
EOL
chmod +x "$WRAPPER_SCRIPT"

# ============================================================
# 8. Create global symlink in /usr/local/bin
# ============================================================
echo "Adding service-tray to system PATH..."
sudo rm -f "$BIN_LINK"
sudo ln -s "$(realpath "$WRAPPER_SCRIPT")" "$BIN_LINK"
echo "Created symbolic link: $BIN_LINK -> $(realpath "$WRAPPER_SCRIPT")" >> "$LOG_FILE"

# ============================================================
# 9. Setup autostart entry
# ============================================================
echo "Setting up autostart entry..."
mkdir -p "$AUTOSTART_DIR"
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

# ============================================================
# 10. Launch application
# ============================================================
echo "Starting Service Tray..."
nohup service-tray >/dev/null 2>&1 &

# ============================================================
# 11. Completion message
# ============================================================
echo "✅ Installation complete!"
echo "Service Tray is now running and will start automatically at login."
echo "Virtual environment created at: $VENV_DIR"
echo "Logs saved to: $LOG_FILE"
echo "You can now run 'service-tray' from any terminal."
