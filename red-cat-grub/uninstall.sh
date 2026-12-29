
#!/usr/bin/env bash
set -Eeuo pipefail

THEME_NAME="red-cat-grub"

GRUB_DIR="/boot/grub"
THEME_TARGET="$GRUB_DIR/themes/$THEME_NAME"

GRUB_DEFAULT="/etc/default/grub"
GRUB_CFG="$GRUB_DIR/grub.cfg"

echo "================================"
echo "     RED CAT GRUB UNINSTALLER"
echo "================================"

# Root check
if [[ "$EUID" -ne 0 ]]; then
    echo "ERROR: Run with sudo."
    exit 1
fi

# Check installation
if [[ ! -d "$THEME_TARGET" ]]; then
    echo "Theme is not installed."
    exit 1
fi

# Find latest backups
BACKUP_DEFAULT="$(
    find /etc -maxdepth 1 -name 'default.grub.qcold-backup-*' \
    -printf '%f\n' | sort -r | head -n 1
)"

BACKUP_CFG="$(
    find "$GRUB_DIR" -maxdepth 1 -name 'grub.cfg.qcold-backup-*' \
    -printf '%f\n' | sort -r | head -n 1
)"

if [[ -z "$BACKUP_DEFAULT" || -z "$BACKUP_CFG" ]]; then
    echo "ERROR: Backup files not found."
    echo "Refusing to modify GRUB configuration."
    exit 1
fi

BACKUP_DEFAULT="/etc/$BACKUP_DEFAULT"
BACKUP_CFG="$GRUB_DIR/$BACKUP_CFG"

echo
echo "Found backups:"
echo "  $BACKUP_DEFAULT"
echo "  $BACKUP_CFG"
echo

read -r -p "Restore previous GRUB configuration? [y/N] " answer

if [[ ! "$answer" =~ ^[Yy]$ ]]; then
    echo "Cancelled."
    exit 0
fi

# Restore configuration
cp -a "$BACKUP_DEFAULT" "$GRUB_DEFAULT"
cp -a "$BACKUP_CFG" "$GRUB_CFG"

# Remove theme
rm -rf -- "$THEME_TARGET"

echo
echo "RED CAT GRUB has been uninstalled."
echo "Previous GRUB configuration restored."
echo "You can reboot now."
