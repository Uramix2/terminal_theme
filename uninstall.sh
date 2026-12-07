#!/usr/bin/env bash
# Uramix Theme — restaure une sauvegarde faite par install.sh
#   ./uninstall.sh                      plus ANCIENNE sauvegarde (= état avant Uramix)
#   ./uninstall.sh <dossier-sauvegarde> sauvegarde précise
set -euo pipefail

BLUE='\033[0;34m'; GREEN='\033[0;32m'; YELLOW='\033[0;33m'; NC='\033[0m'
info() { printf "${BLUE}[*]${NC} %s\n" "$1"; }
ok()   { printf "${GREEN}[+]${NC} %s\n" "$1"; }
warn() { printf "${YELLOW}[!]${NC} %s\n" "$1"; }

BACKUP_DIR="${1:-}"
if [[ -z "$BACKUP_DIR" ]]; then
    BACKUP_DIR=$(ls -trd "$HOME/.config/backup-uramix-"* 2>/dev/null | head -1 || true)
    [[ -n "$BACKUP_DIR" ]] || { warn "Aucune sauvegarde. Usage : ./uninstall.sh <dossier>"; exit 1; }
fi
info "Restauration depuis $BACKUP_DIR"

# Retire d'abord le fond VS Code (fichiers de l'application)
if [[ -x "$HOME/.local/bin/uramix-vscode-wallpaper" ]]; then
    "$HOME/.local/bin/uramix-vscode-wallpaper" --remove || warn "Fond VS Code non retiré"
fi

# La sauvegarde garde les chemins relatifs à $HOME : on recopie tout tel quel
( cd "$BACKUP_DIR" && find . -type f -o -type l ) | while IFS= read -r rel; do
    rel="${rel#./}"
    mkdir -p "$HOME/$(dirname "$rel")"
    cp -a "$BACKUP_DIR/$rel" "$HOME/$rel"
    ok "Restauré ~/$rel"
done

# Fichiers créés par l'installation qui n'existaient pas avant
for f in .tmux.conf .zshrc; do
    [[ -e "$BACKUP_DIR/$f" ]] || { rm -f "$HOME/$f"; ok "Supprimé ~/$f (créé par Uramix)"; }
done

echo ""
ok "Terminé. Ouvre un nouveau terminal."
