#!/usr/bin/env bash
# ═══════════════════════════════════════════════════════════
# Uramix Terminal Theme — One Dark
# Installe : Alacritty (+ tmux + Zsh), VS Code, Vim, bat,
# fastfetch, git-delta, Obsidian, fond d'écran.
#
#   ./install.sh                  installation complète
#   ./install.sh --no-packages    sans apt (dépendances déjà là)
#   ./install.sh --skip-vscode    sans VS Code
#   ./install.sh --skip-wallpaper sans fond d'écran (bureau + VS Code)
#   ./install.sh --no-chsh        ne pas mettre zsh comme shell de connexion
#
# À lancer avec ton utilisateur normal (PAS « sudo ./install.sh ») :
# sudo est demandé uniquement quand c'est nécessaire.
# ═══════════════════════════════════════════════════════════
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
BACKUP_DIR="$HOME/.config/backup-uramix-$(date +%F-%H%M%S)"
DATA_DIR="$HOME/.local/share/uramix"     # images + scripts (indépendants du clone)
CONF_DIR="$HOME/.config/uramix"          # shell.zsh, fzf.zsh, aide tmux

GREEN='\033[0;32m'; BLUE='\033[0;34m'; YELLOW='\033[0;33m'; RED='\033[0;31m'; NC='\033[0m'
info() { printf "${BLUE}[*]${NC} %s\n" "$1"; }
ok()   { printf "${GREEN}[+]${NC} %s\n" "$1"; }
warn() { printf "${YELLOW}[!]${NC} %s\n" "$1"; }
die()  { printf "${RED}[x]${NC} %s\n" "$1" >&2; exit 1; }

# ─── Options ────────────────────────────────────────────
DO_PACKAGES=1; DO_VSCODE=1; DO_WALLPAPER=1; DO_CHSH=1
for arg in "$@"; do
    case "$arg" in
        --no-packages)    DO_PACKAGES=0 ;;
        --skip-vscode)    DO_VSCODE=0 ;;
        --skip-wallpaper) DO_WALLPAPER=0 ;;
        --no-chsh)        DO_CHSH=0 ;;
        -h|--help)        sed -n '2,15p' "$0"; exit 0 ;;
        *) die "Option inconnue : $arg (voir --help)" ;;
    esac
done

# Lancé avec sudo, tout s'installerait dans /root : on refuse.
[[ $EUID -eq 0 && -z "${URAMIX_ALLOW_ROOT:-}" ]] && die "Lance ./install.sh SANS sudo (le script le demande lui-même)."

# ─── Sauvegarde ─────────────────────────────────────────
# Chaque fichier existant est copié avec son chemin relatif à $HOME.
backup() {
    local f="$1"
    [[ -e "$f" || -L "$f" ]] || return 0
    local rel="${f#"$HOME"/}"
    mkdir -p "$BACKUP_DIR/$(dirname "$rel")"
    cp -a "$f" "$BACKUP_DIR/$rel"
}
info "Sauvegarde dans $BACKUP_DIR"
mkdir -p "$BACKUP_DIR"
for f in \
    "$HOME/.zshrc" "$HOME/.tmux.conf" "$HOME/.vimrc" \
    "$HOME/.config/alacritty/alacritty.toml" \
    "$HOME/.config/alacritty/alacritty.yml" \
    "$HOME/.config/tmux/tmux.conf" \
    "$HOME/.config/Code/User/settings.json" \
    "$HOME/.config/bat/config" \
    "$HOME/.config/fastfetch/config.jsonc"; do
    backup "$f"
done
ok "Sauvegarde faite"

# ─── Paquets ────────────────────────────────────────────
# Chaque paquet est testé séparément : un paquet absent de ta version
# (ex. fastfetch sur Debian 12) ne bloque plus toute l'installation.
if (( DO_PACKAGES )); then
    info "Installation des paquets (sudo requis)..."
    sudo apt-get update -qq
    WANTED=(alacritty tmux zsh git curl ca-certificates xz-utils unzip fontconfig python3
            ncurses-term fzf bat htop vim git-delta fastfetch eza wl-clipboard xclip)
    TO_INSTALL=()
    for pkg in "${WANTED[@]}"; do
        dpkg -s "$pkg" &>/dev/null && continue
        # « Candidate: (none) » = paquet inconnu dans les dépôts configurés
        if apt-cache policy "$pkg" 2>/dev/null | grep 'Candidate: [^(]' >/dev/null; then
            TO_INSTALL+=("$pkg")
        else
            warn "Paquet $pkg indisponible dans tes dépôts : ignoré"
        fi
    done
    if (( ${#TO_INSTALL[@]} )); then
        sudo apt-get install -y "${TO_INSTALL[@]}"
    fi
    ok "Paquets prêts"
fi
command -v zsh  >/dev/null || die "zsh est introuvable (installe-le ou retire --no-packages)."
command -v tmux >/dev/null || warn "tmux introuvable : Alacritty lancera zsh sans tmux."

# ─── eza (ls avec icônes) si apt ne l'a pas fourni ──────
if ! command -v eza &>/dev/null; then
    case "$(uname -m)" in
        x86_64)  EZA_ARCH=x86_64 ;;
        aarch64) EZA_ARCH=aarch64 ;;
        *)       EZA_ARCH="" ;;
    esac
    if [[ -n "$EZA_ARCH" ]]; then
        info "Installation de eza dans ~/.local/bin..."
        mkdir -p "$HOME/.local/bin"
        TMP_EZA="$(mktemp -d)"
        if curl -fsSL "https://github.com/eza-community/eza/releases/download/v0.21.0/eza_${EZA_ARCH}-unknown-linux-gnu.tar.gz" \
                | tar -xz -C "$TMP_EZA"; then
            # L'archive contient juste le binaire « eza » (avec ou sans ./ devant)
            install -m 755 "$(find "$TMP_EZA" -type f -name eza | head -1)" "$HOME/.local/bin/eza"
            ok "eza installé"
        else
            warn "eza non installé (ls classique utilisé)"
        fi
        rm -rf "$TMP_EZA"
    fi
fi

# ─── Police JetBrains Mono Nerd Font ────────────────────
# Indispensable pour Alacritty, le prompt (icônes) et VS Code.
FONT_DIR="$HOME/.local/share/fonts/JetBrainsMonoNerd"
# grep sans -q : avec « pipefail », grep -q fermerait le tube trop tôt (SIGPIPE)
# et le test échouerait alors que la police est bien là.
has_font() { fc-list : family 2>/dev/null | grep -i "JetBrainsMono Nerd Font" >/dev/null; }
if ! has_font; then
    info "Installation de JetBrains Mono Nerd Font..."
    TMP_FONT="$(mktemp -d)"
    # Un échec réseau ne doit pas arrêter tout le reste de l'installation
    if curl -fsSL "https://github.com/ryanoasis/nerd-fonts/releases/download/v3.3.0/JetBrainsMono.tar.xz" \
            -o "$TMP_FONT/font.tar.xz"; then
        mkdir -p "$FONT_DIR"
        tar -xf "$TMP_FONT/font.tar.xz" -C "$FONT_DIR"
        fc-cache -f "$FONT_DIR" >/dev/null
    fi
    rm -rf "$TMP_FONT"
fi
if has_font; then
    ok "Police JetBrainsMono Nerd Font disponible"
else
    warn "Police introuvable par fontconfig : les icônes risquent de s'afficher en carrés"
fi

# ─── Oh My Zsh + plugins (archives incluses dans le dépôt) ─
# Plus de script distant : les versions figées de vendor/ sont extraites,
# et l'ancien installeur d'Oh My Zsh ne remplace plus ton .zshrc.
ZSH_DIR="$HOME/.oh-my-zsh"
ZSH_CUSTOM="$ZSH_DIR/custom"
extract_vendor() {                     # $1 = archive, $2 = dossier cible
    [[ -f "$2/.uramix-vendor" || ( -d "$2" && -n "$(ls -A "$2" 2>/dev/null)" ) ]] && return 0
    mkdir -p "$2"
    tar -xzf "$SCRIPT_DIR/vendor/$1" -C "$2"
    touch "$2/.uramix-vendor"
}
info "Oh My Zsh et plugins..."
extract_vendor ohmyzsh.tar.gz "$ZSH_DIR"
extract_vendor zsh-autosuggestions.tar.gz     "$ZSH_CUSTOM/plugins/zsh-autosuggestions"
extract_vendor zsh-syntax-highlighting.tar.gz "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting"
mkdir -p "$ZSH_CUSTOM/themes"
cp "$SCRIPT_DIR/zsh/uramix.zsh-theme" "$ZSH_CUSTOM/themes/uramix.zsh-theme"
ok "Oh My Zsh, autosuggestions, syntax-highlighting et thème uramix installés"

# ─── Zsh : .zshrc ───────────────────────────────────────
# L'ancien .zshrc (sauvegardé) contenait souvent robbyrussell ou l'ancien
# bloc Orbite : il est remplacé. Tes réglages perso vont dans ~/.zshrc.local.
cp "$SCRIPT_DIR/zsh/zshrc" "$HOME/.zshrc"
touch "$HOME/.zshrc.local"
mkdir -p "$CONF_DIR" "$HOME/.cache/zsh"
cp "$SCRIPT_DIR/shell/shell.zsh" "$CONF_DIR/shell.zsh"

# Raccourcis clavier fzf (Ctrl-R, Ctrl-T, Alt-C)
if command -v fzf &>/dev/null; then
    if ! fzf --zsh > "$CONF_DIR/fzf.zsh" 2>/dev/null; then
        # Vieux fzf (Debian 12) : pas d'option --zsh, on prend le fichier fourni
        for kb in /usr/share/doc/fzf/examples/key-bindings.zsh /usr/share/fzf/key-bindings.zsh; do
            [[ -r "$kb" ]] && { cp "$kb" "$CONF_DIR/fzf.zsh"; break; }
        done
    fi
fi
ok ".zshrc installé (réglages perso : ~/.zshrc.local)"

# ─── tmux + lanceurs ────────────────────────────────────
mkdir -p "$HOME/.config/tmux" "$HOME/.local/bin"
cp "$SCRIPT_DIR/tmux/tmux.conf" "$HOME/.config/tmux/tmux.conf"
cp "$SCRIPT_DIR/tmux/AIDE-TMUX.txt" "$CONF_DIR/AIDE-TMUX.txt"
# tmux lit ~/.tmux.conf EN PRIORITÉ : un ancien fichier masquait le thème.
printf '# Uramix : la vraie config est dans ~/.config/tmux/tmux.conf\nsource-file ~/.config/tmux/tmux.conf\n' > "$HOME/.tmux.conf"
install -m 755 "$SCRIPT_DIR/bin/uramix-tmux" "$HOME/.local/bin/uramix-tmux"
install -m 755 "$SCRIPT_DIR/bin/uramix-copy" "$HOME/.local/bin/uramix-copy"
for name in t droite bas grille; do          # commandes courtes : t, droite, bas, grille
    ln -sfn uramix-tmux "$HOME/.local/bin/$name"
done
ok "tmux configuré (t aide pour l'aide)"

# ─── Alacritty ──────────────────────────────────────────
# Le format de config dépend de la version : Debian 12 a Alacritty 0.11, qui
# ignore complètement alacritty.toml (il lui faut alacritty.yml).
ALA_VER="0.99"
if command -v alacritty &>/dev/null; then
    ALA_VER="$(alacritty --version)"
else
    warn "Alacritty non installé : config écrite au format récent"
fi
python3 -I "$SCRIPT_DIR/scripts/alacritty_compat.py" \
    "$SCRIPT_DIR/alacritty/alacritty.toml" "$HOME/.config/alacritty" "$HOME" "$ALA_VER"
ok "Alacritty configuré (${ALA_VER})"

# ─── Autres outils ──────────────────────────────────────
cp "$SCRIPT_DIR/vim/.vimrc" "$HOME/.vimrc"
mkdir -p "$HOME/.config/bat" "$HOME/.config/fastfetch"
cp "$SCRIPT_DIR/bat/config" "$HOME/.config/bat/config"
cp "$SCRIPT_DIR/fastfetch/config.jsonc" "$HOME/.config/fastfetch/config.jsonc"
if [[ -f "$HOME/.config/htop/htoprc" ]]; then
    sed -i 's/^color_scheme=.*/color_scheme=6/' "$HOME/.config/htop/htoprc"
fi
ok "vim, bat, fastfetch, htop configurés"

# ─── Fond d'écran (bureau) ──────────────────────────────
# Alacritty n'affiche pas d'image : l'image devient le fond du bureau
# et la fenêtre (opacity 0.85) la laisse voir par transparence.
mkdir -p "$DATA_DIR"
cp "$SCRIPT_DIR/assets/images/terminal.jpg" "$SCRIPT_DIR/assets/images/vscode.png" "$DATA_DIR/"
if (( DO_WALLPAPER )); then
    WALL="$DATA_DIR/terminal.jpg"
    DESKTOP="${XDG_CURRENT_DESKTOP:-}"
    if [[ "$DESKTOP" == *GNOME* || "$DESKTOP" == *Unity* || "$DESKTOP" == *Budgie* ]] && command -v gsettings &>/dev/null; then
        gsettings set org.gnome.desktop.background picture-uri      "file://$WALL"
        gsettings set org.gnome.desktop.background picture-uri-dark "file://$WALL" 2>/dev/null || true
        gsettings set org.gnome.desktop.background picture-options  zoom
        ok "Fond d'écran GNOME appliqué"
    elif [[ "$DESKTOP" == *KDE* ]] && command -v plasma-apply-wallpaperimage &>/dev/null; then
        plasma-apply-wallpaperimage "$WALL" >/dev/null && ok "Fond d'écran KDE appliqué"
    elif [[ "$DESKTOP" == *XFCE* ]] && command -v xfconf-query &>/dev/null; then
        # XFCE : une propriété par écran/espace de travail
        for prop in $(xfconf-query -c xfce4-desktop -l | grep 'last-image$'); do
            xfconf-query -c xfce4-desktop -p "$prop" -s "$WALL"
        done
        ok "Fond d'écran XFCE appliqué"
    else
        warn "Bureau « ${DESKTOP:-inconnu} » non géré : mets $WALL en fond d'écran à la main"
    fi
fi

# ─── VS Code ────────────────────────────────────────────
# Trois installations possibles :
#   - paquet .deb / snap : commande « code », réglages dans ~/.config/Code
#   - Flatpak (installé depuis « Logiciels » sous GNOME) : pas de commande
#     « code » et réglages dans ~/.var/app/com.visualstudio.code/...
VSCODE_KIND=""
if command -v code &>/dev/null; then
    VSCODE_KIND="native"
    CODE_CLI=(code)
    CODE_USER_DIR="$HOME/.config/Code/User"
elif command -v flatpak &>/dev/null && flatpak info com.visualstudio.code &>/dev/null; then
    VSCODE_KIND="flatpak"
    CODE_CLI=(flatpak run --command=code com.visualstudio.code)
    CODE_USER_DIR="$HOME/.var/app/com.visualstudio.code/config/Code/User"
fi

if (( DO_VSCODE )) && [[ -z "$VSCODE_KIND" ]]; then
    warn "VS Code introuvable (ni commande « code », ni Flatpak) : étape ignorée"
elif (( DO_VSCODE )); then
    info "Configuration de VS Code ($VSCODE_KIND)..."
    backup "$CODE_USER_DIR/settings.json"
    MERGE_ARGS=()
    [[ "$VSCODE_KIND" == flatpak ]] && MERGE_ARGS=(--flatpak)
    # Fusion : tes réglages perso restent, ceux du thème sont ajoutés/remplacés
    python3 -I "$SCRIPT_DIR/scripts/merge_vscode_settings.py" \
        "$SCRIPT_DIR/vscode/settings.json" "$CODE_USER_DIR/settings.json" "${MERGE_ARGS[@]}"

    # Thème « Atom One Dark », icônes, Error Lens (erreurs écrites dans la ligne)
    # et Python (sans lui, Error Lens n'a aucune erreur Python à afficher).
    INSTALLED_EXT="$("${CODE_CLI[@]}" --list-extensions 2>/dev/null || true)"
    for ext in akamud.vscode-theme-onedark PKief.material-icon-theme usernamehw.errorlens ms-python.python; do
        if grep -ix "$ext" <<< "$INSTALLED_EXT" >/dev/null; then
            ok "Extension $ext déjà là"
        elif "${CODE_CLI[@]}" --install-extension "$ext" --force >/dev/null 2>&1; then
            ok "Extension $ext installée"
        else
            warn "Échec de l'installation de $ext : ${CODE_CLI[*]} --install-extension $ext"
        fi
    done

    # Fond sous le code : modifie le CSS de VS Code (fichiers système -> sudo).
    # Impossible en Flatpak (fichiers de l'application en lecture seule).
    install -m 644 "$SCRIPT_DIR/scripts/vscode_wallpaper.py" "$DATA_DIR/vscode_wallpaper.py"
    CODE_APP=""
    if [[ "$VSCODE_KIND" == native ]]; then
        for d in /usr/share/code/resources/app /opt/visual-studio-code/resources/app /usr/lib/code/resources/app; do
            [[ -f "$d/product.json" ]] && { CODE_APP="$d"; break; }
        done
    fi
    if [[ -n "$CODE_APP" ]]; then
        SUDO=""; [[ -w "$CODE_APP/out/vs/workbench" ]] || SUDO="sudo"
        # Petit script pour réappliquer le fond après une mise à jour de VS Code
        cat > "$HOME/.local/bin/uramix-vscode-wallpaper" <<EOF
#!/bin/sh
# Réapplique (ou --remove pour retirer) le fond Uramix dans VS Code
exec $SUDO python3 -I "$DATA_DIR/vscode_wallpaper.py" --app-dir "$CODE_APP" --image "$DATA_DIR/vscode.png" --backup-dir "$DATA_DIR/code-backups" "\$@"
EOF
        chmod 755 "$HOME/.local/bin/uramix-vscode-wallpaper"
        if (( DO_WALLPAPER )); then
            "$HOME/.local/bin/uramix-vscode-wallpaper" || warn "Fond VS Code non appliqué"
        fi
    elif (( DO_WALLPAPER )); then
        warn "Fond sous le code non appliqué (VS Code $VSCODE_KIND : fichiers non modifiables)"
    fi
    ok "VS Code configuré"
fi

# ─── Obsidian ───────────────────────────────────────────
OBSIDIAN_VAULTS="$HOME/.config/obsidian/obsidian.json"
if [[ -f "$OBSIDIAN_VAULTS" ]]; then
    info "Configuration d'Obsidian..."
    # Chemins passés en arguments (et non collés dans le code Python)
    python3 -I - "$OBSIDIAN_VAULTS" "$SCRIPT_DIR/obsidian/uramix-onedark.css" <<'PY' || warn "Obsidian non configuré"
import json, os, shutil, sys
vaults_file, css = sys.argv[1], sys.argv[2]
for vault in json.load(open(vaults_file)).get('vaults', {}).values():
    root = vault.get('path')
    if not root or not os.path.isdir(root):
        continue
    snippets = os.path.join(root, '.obsidian', 'snippets')
    os.makedirs(snippets, exist_ok=True)
    shutil.copy(css, snippets)
    appear = os.path.join(root, '.obsidian', 'appearance.json')
    data = json.load(open(appear)) if os.path.exists(appear) else {}
    data['monospaceFontFamily'] = 'JetBrainsMono Nerd Font'
    enabled = data.setdefault('enabledCssSnippets', [])
    if 'uramix-onedark' not in enabled:
        enabled.append('uramix-onedark')
    json.dump(data, open(appear, 'w'), indent=2)
PY
    ok "Obsidian configuré"
fi

# ─── git-delta ──────────────────────────────────────────
if command -v delta &>/dev/null; then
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
    ok "git-delta configuré"
fi

# ─── Shell de connexion + terminal par défaut ───────────
ZSH_BIN="$(command -v zsh)"
if (( DO_CHSH )) && [[ "$(getent passwd "$USER" | cut -d: -f7)" != "$ZSH_BIN" ]]; then
    info "zsh devient ton shell par défaut..."
    sudo chsh -s "$ZSH_BIN" "$USER" && ok "Shell par défaut : zsh (effectif à la prochaine connexion)" \
        || warn "chsh a échoué : lance « chsh -s $ZSH_BIN » à la main"
fi
if command -v alacritty &>/dev/null; then
    sudo update-alternatives --set x-terminal-emulator "$(command -v alacritty)" 2>/dev/null || true
    command -v gsettings &>/dev/null && \
        gsettings set org.gnome.desktop.default-applications.terminal exec alacritty 2>/dev/null || true
fi

# ─── Vérification ───────────────────────────────────────
# Contrôle ce qui a réellement été appliqué, pour savoir tout de suite ce qui manque.
echo ""
info "Vérification :"
check() {   # $1 = description, reste = commande de test
    local label="$1"; shift
    if "$@" >/dev/null 2>&1; then ok "$label"; else warn "$label : NON"; fi
}
if [[ -f "$HOME/.config/alacritty/alacritty.yml" ]]; then
    check "Alacritty : config YAML (ancienne version)" grep -q uramix-tmux "$HOME/.config/alacritty/alacritty.yml"
else
    check "Alacritty : config TOML" grep -q uramix-tmux "$HOME/.config/alacritty/alacritty.toml"
fi
check "Zsh : ~/.zshrc Uramix" grep -q 'ZSH_THEME="uramix"' "$HOME/.zshrc"
check "Zsh : thème + plugins présents" test -f "$ZSH_CUSTOM/themes/uramix.zsh-theme" -a -d "$ZSH_CUSTOM/plugins/zsh-autosuggestions"
check "Zsh : shell par défaut" test "$(getent passwd "$USER" | cut -d: -f7)" = "$ZSH_BIN"
check "Police JetBrainsMono Nerd Font" has_font
check "tmux : ~/.tmux.conf -> config Uramix" grep -q 'config/tmux/tmux.conf' "$HOME/.tmux.conf"
if (( DO_VSCODE )) && [[ -n "$VSCODE_KIND" ]]; then
    check "VS Code : thème + police dans settings.json" \
        grep -q 'JetBrainsMono Nerd Font' "$CODE_USER_DIR/settings.json"
    INSTALLED_EXT="$("${CODE_CLI[@]}" --list-extensions 2>/dev/null || true)"
    for ext in akamud.vscode-theme-onedark usernamehw.errorlens PKief.material-icon-theme; do
        check "VS Code : extension $ext" grep -ix "$ext" <<< "$INSTALLED_EXT"
    done
fi

# ─── Fin ────────────────────────────────────────────────
echo ""
printf "${GREEN}═══════════════════════════════════════════════${NC}\n"
printf "${GREEN}  Uramix One Dark installé !${NC}\n"
printf "${GREEN}═══════════════════════════════════════════════${NC}\n"
info "Sauvegarde : $BACKUP_DIR  (./uninstall.sh pour revenir en arrière)"
info "Ferme TOUTES les fenêtres Alacritty puis rouvre-en une"
info "Si une vieille session tmux reste affichée : tmux kill-server"
info "VS Code : ferme-le complètement puis relance-le"
