#!/bin/bash
# open-dictate installer — voice dictation with the free Gemini API
# Usage: bash install.sh
set -e
DIR="$(cd "$(dirname "$0")" && pwd)"
BIN="$HOME/.local/bin/dictate"
CONFIG_DIR="$HOME/.config/open-dictate"

echo "== Installing dependencies =="
if command -v pacman >/dev/null; then
    sudo pacman -S --needed --noconfirm wl-clipboard python-pyqt6 libnotify pipewire ydotool
elif command -v apt >/dev/null; then
    sudo apt update && sudo apt install -y wl-clipboard python3-pyqt6 libnotify-bin pipewire-bin ydotool
elif command -v dnf >/dev/null; then
    sudo dnf install -y wl-clipboard python3-pyqt6 libnotify pipewire-utils ydotool
elif command -v zypper >/dev/null; then
    sudo zypper install -y wl-clipboard python3-PyQt6 libnotify-tools pipewire-tools ydotool
else
    echo "WARNING: unknown package manager. Install manually:"
    echo "  wl-clipboard, PyQt6 (Python 3), libnotify, pipewire (pw-record), ydotool"
fi

echo "== Setting up auto-paste (ydotoold service) =="
if [ -f "$DIR/ydotoold.service" ] && command -v ydotoold >/dev/null; then
    sudo cp "$DIR/ydotoold.service" /etc/systemd/system/ydotoold.service
    sudo systemctl daemon-reload
    sudo systemctl enable --now ydotoold.service
else
    echo "WARNING: ydotool not available — auto-paste will be disabled."
    echo "(The text will still go to the clipboard and the review window.)"
fi

echo "== Installing files =="
install -Dm755 "$DIR/dictate" "$BIN"
mkdir -p "$CONFIG_DIR"
chmod 700 "$CONFIG_DIR"

mkdir -p "$HOME/.local/share/applications"
cat > "$HOME/.local/share/applications/open-dictate.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=Dictation
Comment=Voice dictation with the free Gemini API
Exec=$BIN
Icon=audio-input-microphone
Terminal=false
Categories=Utility;
EOF

echo "== API key =="
if [ -f "$CONFIG_DIR/api_key" ]; then
    echo "API key already configured."
else
    echo "Create a FREE Gemini API key at: https://aistudio.google.com/apikey"
    read -r -p "Paste your API key here (or press Enter to do it later): " APIKEY
    if [ -n "$APIKEY" ]; then
        printf '%s' "$APIKEY" > "$CONFIG_DIR/api_key"
        chmod 600 "$CONFIG_DIR/api_key"
        echo "API key saved."
    else
        echo "Later, save it with:  echo 'YOUR-KEY' > $CONFIG_DIR/api_key"
    fi
fi

echo "== Keyboard shortcut =="
if command -v kbuildsycoca6 >/dev/null && command -v kwriteconfig6 >/dev/null; then
    kbuildsycoca6 2>/dev/null || true
    kwriteconfig6 --file kglobalshortcutsrc --group services \
        --group open-dictate.desktop --key _launch "Ctrl+Alt+D"
    echo "KDE shortcut registered: Ctrl+Alt+D"
    echo "IMPORTANT: log out and back in — KDE only activates new app"
    echo "shortcuts at session start."
else
    echo "Non-KDE desktop detected. Bind a keyboard shortcut manually to:"
    echo "  $BIN"
    echo "(GNOME: Settings > Keyboard > Custom Shortcuts)"
fi

echo ""
echo "======================================================"
echo "Done! Usage: press the hotkey, speak, press it again."
echo "The text is pasted at your cursor, copied to the"
echo "clipboard, and shown in a review window."
echo "======================================================"
