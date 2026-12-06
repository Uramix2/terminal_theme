#!/usr/bin/env bash
# ═══════════════════════════════════════════════════════════
# Uramix Terminal Theme — One Dark
# Auto-installer for Alacritty, Zsh, tmux, VS Code,
# Obsidian, Vim, bat, fastfetch, git-delta
# ═══════════════════════════════════════════════════════════
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
BACKUP_DIR="$HOME/.config/backup-uramix-$(date +%F-%H%M%S)"
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[0;33m'
RED='\033[0;31m'
NC='\033[0m'

info()  { printf "${BLUE}[*]${NC} %s\n" "$1"; }
ok()    { printf "${GREEN}[+]${NC} %s\n" "$1"; }
warn()  { printf "${YELLOW}[!]${NC} %s\n" "$1"; }

# ─── Backup ─────────────────────────────────────────────
info "Creating backup in $BACKUP_DIR"
mkdir -p "$BACKUP_DIR"
for f in \
    "$HOME/.config/alacritty/alacritty.toml" \
    "$HOME/.config/tmux/tmux.conf" \
    "$HOME/.config/Code/User/settings.json" \
    "$HOME/.config/bat/config" \
    "$HOME/.config/fastfetch/config.jsonc" \
    "$HOME/.config/orbite/shell.zsh" \
    "$HOME/.vimrc" \
    "$HOME/.zshrc"; do
    [[ -f "$f" ]] && cp "$f" "$BACKUP_DIR/$(basename "$f").bak" 2>/dev/null || true
done
ok "Backup done"

# ─── Dependencies ───────────────────────────────────────
info "Installing packages (requires sudo)..."
PACKAGES=(alacritty tmux zsh bat fastfetch git-delta htop fzf)
MISSING=()
for pkg in "${PACKAGES[@]}"; do
    if ! dpkg -s "$pkg" &>/dev/null; then
        MISSING+=("$pkg")
    fi
done
if [[ ${#MISSING[@]} -gt 0 ]]; then
    info "Installing: ${MISSING[*]}"
    sudo apt update -qq
    sudo apt install -y "${MISSING[@]}"
    ok "Packages installed"
else
    ok "All packages already installed"
fi

# ─── Oh My Zsh ──────────────────────────────────────────
if [[ ! -d "$HOME/.oh-my-zsh" ]]; then
    info "Installing Oh My Zsh..."
    RUNZSH=no CHSH=no sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
    ok "Oh My Zsh installed"
else
    ok "Oh My Zsh already installed"
fi

# ─── Zsh plugins ────────────────────────────────────────
ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"
if [[ ! -d "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting" ]]; then
    info "Installing zsh-syntax-highlighting..."
    git clone --depth=1 https://github.com/zsh-users/zsh-syntax-highlighting.git "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting"
fi
if [[ ! -d "$ZSH_CUSTOM/plugins/zsh-autosuggestions" ]]; then
    info "Installing zsh-autosuggestions..."
    git clone --depth=1 https://github.com/zsh-users/zsh-autosuggestions.git "$ZSH_CUSTOM/plugins/zsh-autosuggestions"
fi
ok "Zsh plugins ready"

# ─── JetBrains Mono Nerd Font ───────────────────────────
FONT_DIR="$HOME/.local/share/fonts/JetBrainsMono"
if [[ ! -d "$FONT_DIR" ]] || [[ -z "$(ls "$FONT_DIR"/*.ttf 2>/dev/null)" ]]; then
    info "Installing JetBrains Mono Nerd Font..."
    FONT_VERSION="v3.3.0"
    FONT_URL="https://github.com/ryanoasis/nerd-fonts/releases/download/${FONT_VERSION}/JetBrainsMono.tar.xz"
    TMP_FONT="$(mktemp -d)"
    curl -fsSL "$FONT_URL" -o "$TMP_FONT/font.tar.xz"
    mkdir -p "$FONT_DIR"
    tar -xf "$TMP_FONT/font.tar.xz" -C "$FONT_DIR"
    fc-cache -f "$FONT_DIR"
    rm -rf "$TMP_FONT"
    ok "Font installed"
else
    ok "JetBrains Mono Nerd Font already installed"
fi

# ─── Eza ────────────────────────────────────────────────
if ! command -v eza &>/dev/null; then
    info "Installing eza..."
    sudo apt install -y eza 2>/dev/null || {
        warn "eza not in apt, installing from GitHub..."
        EZA_URL="https://github.com/eza-community/eza/releases/latest/download/eza_x86_64-unknown-linux-gnu.tar.gz"
        curl -fsSL "$EZA_URL" | sudo tar -xz -C /usr/local/bin/
    }
    ok "eza installed"
else
    ok "eza already installed"
fi

# ─── Config files ───────────────────────────────────────
info "Installing config files..."

mkdir -p "$HOME/.config/alacritty"
cp "$SCRIPT_DIR/alacritty/alacritty.toml" "$HOME/.config/alacritty/alacritty.toml"

cp "$SCRIPT_DIR/zsh/uramix.zsh-theme" "$ZSH_CUSTOM/themes/uramix.zsh-theme"

mkdir -p "$HOME/.config/tmux"
cp "$SCRIPT_DIR/tmux/tmux.conf" "$HOME/.config/tmux/tmux.conf"

mkdir -p "$HOME/.config/orbite"
cp "$SCRIPT_DIR/shell/shell.zsh" "$HOME/.config/orbite/shell.zsh"

cp "$SCRIPT_DIR/vim/.vimrc" "$HOME/.vimrc"

mkdir -p "$HOME/.config/bat"
cp "$SCRIPT_DIR/bat/config" "$HOME/.config/bat/config"

mkdir -p "$HOME/.config/fastfetch"
cp "$SCRIPT_DIR/fastfetch/config.jsonc" "$HOME/.config/fastfetch/config.jsonc"

ok "Config files installed"

# ─── VS Code ───────────────────────────────────────────
if command -v code &>/dev/null; then
    info "Configuring VS Code..."
    mkdir -p "$HOME/.config/Code/User"
    cp "$SCRIPT_DIR/vscode/settings.json" "$HOME/.config/Code/User/settings.json"

    EXTENSIONS=(akamud.vscode-theme-onedark usernamehw.errorlens PKief.material-icon-theme)
    INSTALLED_EXT=$(code --list-extensions 2>/dev/null || true)
    for ext in "${EXTENSIONS[@]}"; do
        if ! echo "$INSTALLED_EXT" | grep -qi "$ext"; then
            code --install-extension "$ext" --force 2>/dev/null || warn "Could not install $ext"
        fi
    done
    ok "VS Code configured"
else
    warn "VS Code not found, skipping"
fi

# ─── Obsidian ──────────────────────────────────────────
OBSIDIAN_VAULTS="$HOME/.config/obsidian/obsidian.json"
if [[ -f "$OBSIDIAN_VAULTS" ]]; then
    info "Configuring Obsidian..."
    VAULT_PATHS=$(python3 -I -c "
import json, sys
with open('$OBSIDIAN_VAULTS') as f:
    data = json.load(f)
for v in data.get('vaults', {}).values():
    print(v.get('path', ''))
" 2>/dev/null || true)

    while IFS= read -r vault; do
        [[ -z "$vault" ]] && continue
        SNIPPET_DIR="$vault/.obsidian/snippets"
        mkdir -p "$SNIPPET_DIR"
        cp "$SCRIPT_DIR/obsidian/uramix-onedark.css" "$SNIPPET_DIR/"
        APPEAR="$vault/.obsidian/appearance.json"
        python3 -I -c "
import json, os
p = '$APPEAR'
data = json.load(open(p)) if os.path.exists(p) else {}
data['monospaceFontFamily'] = 'JetBrainsMono Nerd Font'
snippets = data.get('enabledCssSnippets', [])
if 'uramix-onedark' not in snippets:
    snippets.append('uramix-onedark')
data['enabledCssSnippets'] = snippets
data['theme'] = 'obsidian'
with open(p, 'w') as f:
    json.dump(data, f, indent=2)
" 2>/dev/null || warn "Could not update $APPEAR"
    done <<< "$VAULT_PATHS"
    ok "Obsidian configured"
else
    warn "Obsidian not found, skipping"
fi

# ─── Git delta ──────────────────────────────────────────
if command -v delta &>/dev/null; then
    info "Configuring git-delta..."
    git config --global core.pager delta
    git config --global interactive.diffFilter "delta --color-only"
    git config --global delta.navigate true
    git config --global delta.dark true
    git config --global delta.syntax-theme OneHalfDark
    git config --global delta.side-by-side true
    git config --global delta.line-numbers true
    git config --global delta.line-numbers-minus-style "#e06c75"
    git config --global delta.line-numbers-plus-style "#98c379"
    git config --global delta.line-numbers-zero-style "#5c6370"
    git config --global delta.minus-style 'syntax "#3c2729"'
    git config --global delta.minus-emph-style 'syntax "#5c3034"'
    git config --global delta.plus-style 'syntax "#2a3429"'
    git config --global delta.plus-emph-style 'syntax "#3a5435"'
    git config --global delta.file-style "#61afef bold"
    git config --global delta.file-decoration-style "#61afef ul"
    git config --global delta.hunk-header-style "syntax bold"
    git config --global delta.hunk-header-decoration-style "#3e4452 ul"
    git config --global merge.conflictstyle diff3
    git config --global diff.colorMoved default
    ok "git-delta configured"
else
    warn "git-delta not found, skipping"
fi

# ─── Default terminal ──────────────────────────────────
if command -v alacritty &>/dev/null; then
    info "Setting Alacritty as default terminal..."
    sudo update-alternatives --set x-terminal-emulator /usr/bin/alacritty 2>/dev/null || true
    if command -v gsettings &>/dev/null; then
        gsettings set org.gnome.desktop.default-applications.terminal exec alacritty 2>/dev/null || true
    fi
    ok "Default terminal set to Alacritty"
fi

# ─── htop ──────────────────────────────────────────────
if command -v htop &>/dev/null; then
    HTOP_CONF="$HOME/.config/htop/htoprc"
    if [[ -f "$HTOP_CONF" ]]; then
        sed -i 's/^color_scheme=.*/color_scheme=6/' "$HTOP_CONF"
        ok "htop dark theme set"
    fi
fi

# ─── Done ──────────────────────────────────────────────
echo ""
printf "${GREEN}═══════════════════════════════════════════════${NC}\n"
printf "${GREEN}  Uramix One Dark theme installed!${NC}\n"
printf "${GREEN}═══════════════════════════════════════════════${NC}\n"
echo ""
info "Backup saved to: $BACKUP_DIR"
info "Run 'source ~/.zshrc' or open a new terminal"
info "Reload VS Code: Ctrl+Shift+P > 'Reload Window'"
echo ""
