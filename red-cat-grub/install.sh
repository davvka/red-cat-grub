
#!/usr/bin/env bash
set -Eeuo pipefail

# GRUB Theme Installer
# Supported: Arch Linux + GRUB 2

THEME_NAME="red-cat-grub"
THEME_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/theme"

GRUB_DIR="/boot/grub"
THEME_TARGET="$GRUB_DIR/themes/$THEME_NAME"
GRUB_DEFAULT="/etc/default/grub"
GRUB_CFG="$GRUB_DIR/grub.cfg"

THEME_CONFIG="$THEME_TARGET/theme.txt"

TIMESTAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP_DEFAULT="$GRUB_DEFAULT.grubcat-backup-$TIMESTAMP"
BACKUP_CFG="$GRUB_CFG.grubcat-backup-$TIMESTAMP"

TMP_CFG=""

rollback() {
    echo
    echo "Installation failed. Rolling back..."

    cp -a "$BACKUP_DEFAULT" "$GRUB_DEFAULT"
    cp -a "$BACKUP_CFG" "$GRUB_CFG"
    rm -rf "$THEME_TARGET"

    echo "Previous configuration restored."
}

cleanup() {
    [[ -z "$TMP_CFG" ]] || rm -f "$TMP_CFG"
}

trap cleanup EXIT

fail() {
    echo "ERROR: $1" >&2
    exit 1
}

echo "================================"
echo "      red-cat-grub"
echo "================================"

# Root check
[[ "$EUID" -eq 0 ]] || fail "Run with sudo."

# Dependencies
command -v grub-mkconfig >/dev/null || fail "GRUB is not installed."
command -v grub-script-check >/dev/null || fail "grub-script-check not found."

# Required files
[[ -d "$THEME_DIR" ]] || fail "Theme directory not found."

for file in theme.txt background.png dejavu_14.pf2 dejavu_bold_14.pf2; do
    [[ -f "$THEME_DIR/$file" ]] || fail "Missing file: $file"
done

[[ -f "$GRUB_DEFAULT" ]] || fail "/etc/default/grub not found."
[[ -d "$GRUB_DIR" ]] || fail "/boot/grub not found."
[[ -f "$GRUB_CFG" ]] || fail "Existing grub.cfg not found."

# Prevent overwriting another installation
[[ ! -e "$THEME_TARGET" ]] || fail "Theme directory already exists: $THEME_TARGET"

# Backup
echo "[1/5] Creating backups..."

cp -a "$GRUB_DEFAULT" "$BACKUP_DEFAULT"
cp -a "$GRUB_CFG" "$BACKUP_CFG"

# Install theme
echo "[2/5] Installing theme..."

mkdir -p "$GRUB_DIR/themes"
mkdir -p "$THEME_TARGET"

cp -a "$THEME_DIR/." "$THEME_TARGET/"

# Update GRUB configuration
echo "[3/5] Updating GRUB configuration..."

if grep -qE '^[[:space:]]*GRUB_THEME=' "$GRUB_DEFAULT"; then
    sed -i -E \
        "s|^[[:space:]]*GRUB_THEME=.*|GRUB_THEME=\"$THEME_CONFIG\"|" \
        "$GRUB_DEFAULT"
else
    printf '\nGRUB_THEME="%s"\n' "$THEME_CONFIG" >> "$GRUB_DEFAULT"
fi

# Generate temporary GRUB configuration
echo "[4/5] Generating GRUB configuration..."

TMP_CFG="$(mktemp)"

if ! grub-mkconfig -o "$TMP_CFG"; then
    rollback
    fail "grub-mkconfig failed."
fi

# Validate configuration
if ! grub-script-check "$TMP_CFG"; then
    rollback
    fail "Generated GRUB configuration is invalid."
fi

# Apply configuration
install -m 644 "$TMP_CFG" "$GRUB_CFG"

echo "[5/5] Installation complete!"

echo
echo "Theme: $THEME_TARGET"
echo "Backup: $BACKUP_DEFAULT"
echo "GRUB config backup: $BACKUP_CFG"
echo
echo "Reboot to see your new GRUB theme."

