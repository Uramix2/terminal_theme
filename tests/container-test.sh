#!/bin/sh
# Test CI : installation réelle dans un conteneur Debian, avec un utilisateur normal.
set -eu
export DEBIAN_FRONTEND=noninteractive
apt-get update -qq
apt-get install -y -qq zsh tmux git curl ca-certificates xz-utils fontconfig python3 fzf sudo passwd alacritty ncurses-term >/dev/null
useradd -m -s /bin/bash testeur
cp -r /workspace /home/testeur/terminal_theme && chown -R testeur: /home/testeur/terminal_theme
su testeur -c 'cd ~/terminal_theme && ./install.sh --no-packages --skip-vscode --skip-wallpaper --no-chsh'
# Zsh doit charger le thème et les deux plugins
su testeur -c 'TERM=xterm-256color zsh -i -c "
  [ \"\$ZSH_THEME\" = uramix ] || exit 1
  (( \$+functions[_uramix_precmd] )) || exit 2
  (( \$+functions[_zsh_autosuggest_start] )) || exit 3
  (( \$+functions[_zsh_highlight] )) || exit 4
  echo zsh-OK"'
# tmux doit lire la config Uramix via ~/.tmux.conf
su testeur -c 'tmux -L ci new-session -d "sleep 3" && tmux -L ci show -g status-left | grep -q URAMIX && tmux -L ci kill-server && echo tmux-OK'
# Alacritty : le bon format selon la version (Debian 12 = 0.11 -> YAML, Debian 13 -> TOML)
alacritty --version
C=/home/testeur/.config/alacritty
if [ -f $C/alacritty.yml ]; then
    grep -q '"program": "/home/testeur/.local/bin/uramix-tmux"' $C/alacritty.yml && echo alacritty-yml-OK
else
    grep -q 'program = "/home/testeur/.local/bin/uramix-tmux"' $C/alacritty.toml && echo alacritty-toml-OK
fi
su testeur -c 'fc-list : family | grep -i "JetBrainsMono Nerd Font" >/dev/null' && echo police-OK
