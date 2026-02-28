#!/bin/bash
# Setup: install GPG encrypt/decrypt scripts into Nautilus right-click menu.

set -e

SCRIPTS_DIR="$HOME/.local/share/nautilus/scripts"
OK=true

echo "Checking requirements..."

if ! command -v gpg &>/dev/null; then
    echo "  ERROR: gpg not found."
    echo "         Fedora: sudo dnf install gnupg2"
    echo "         Ubuntu: sudo apt install gnupg2"
    OK=false
else
    echo "  OK: gpg ($(gpg --version | head -1))"
fi

if ! command -v notify-send &>/dev/null; then
    echo "  WARNING: notify-send not found — desktop notifications will not work."
    echo "           Fedora: sudo dnf install libnotify"
    echo "           Ubuntu: sudo apt install libnotify-bin"
else
    echo "  OK: notify-send"
fi

if ! command -v pinentry-gnome3 &>/dev/null; then
    echo "  WARNING: pinentry-gnome3 not found — YubiKey PIN entry may fail on Wayland."
    echo "           Fedora: sudo dnf install pinentry-gnome3"
    echo "           Ubuntu: sudo apt install pinentry-gnome3"
else
    echo "  OK: pinentry-gnome3"
fi

if ! gpg --list-secret-keys --with-colons 2>/dev/null | grep -q "^sec\|^ssb"; then
    echo "  WARNING: No GPG secret key stub found."
    echo "           Plug in your YubiKey and run: gpg --card-status"
else
    uid=$(gpg --list-secret-keys --with-colons 2>/dev/null | awk -F: '/^uid/{print $10; exit}')
    echo "  OK: GPG key found ($uid)"
fi

if [[ "$OK" == false ]]; then
    echo ""
    echo "Please fix the errors above before continuing."
    exit 1
fi

echo ""
echo "Installing scripts to $SCRIPTS_DIR ..."
mkdir -p "$SCRIPTS_DIR"
cp scripts/Encrypt "$SCRIPTS_DIR/Encrypt"
cp scripts/Decrypt "$SCRIPTS_DIR/Decrypt"
chmod +x "$SCRIPTS_DIR/Encrypt" "$SCRIPTS_DIR/Decrypt"

echo ""
echo "Done. Restarting Nautilus to activate the Scripts menu..."
nautilus -q 2>/dev/null || true
echo ""
echo "Right-click any file in Nautilus: Scripts -> Encrypt"
echo "Right-click any .gpg file:        Scripts -> Decrypt"
