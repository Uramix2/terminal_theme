#!/usr/bin/env bash
# Uramix Theme — Restore from backup
set -euo pipefail

BLUE='\033[0;34m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
NC='\033[0m'

info() { printf "${BLUE}[*]${NC} %s\n" "$1"; }
ok()   { printf "${GREEN}[+]${NC} %s\n" "$1"; }
warn() { printf "${YELLOW}[!]${NC} %s\n" "$1"; }

BACKUP_DIR="${1:-}"
if [[ -z "$BACKUP_DIR" ]]; then
    LATEST=$(ls -td "$HOME/.config/backup-uramix-"* 2>/dev/null | head -1)
    if [[ -z "$LATEST" ]]; then
        warn "No backup found. Usage: ./uninstall.sh <backup-dir>"
        exit 1
    fi
    BACKUP_DIR="$LATEST"
fi

info "Restoring from $BACKUP_DIR"

restore() {
    local bak="$BACKUP_DIR/$1.bak"
    local dest="$2"
    if [[ -f "$bak" ]]; then
        mkdir -p "$(dirname "$dest")"
        cp "$bak" "$dest"
        ok "Restored $dest"
    fi
}

restore "alacritty.toml" "$HOME/.config/alacritty/alacritty.toml"
restore "tmux.conf"      "$HOME/.config/tmux/tmux.conf"
restore "settings.json"  "$HOME/.config/Code/User/settings.json"
restore "config"         "$HOME/.config/bat/config"
restore "config.jsonc"   "$HOME/.config/fastfetch/config.jsonc"
restore "shell.zsh"      "$HOME/.config/orbite/shell.zsh"
restore ".vimrc"         "$HOME/.vimrc"
restore ".zshrc"         "$HOME/.zshrc"

echo ""
ok "Backup restored. Run 'source ~/.zshrc' to apply."
