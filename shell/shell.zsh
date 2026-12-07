# Uramix: One Dark palette for shell tools.
# Replaces old Orbite colours.

export LS_COLORS='rs=0:fi=38;2;171;178;191:di=1;38;2;97;175;239:ln=38;2;86;182;194:or=1;38;2;224;108;117:ex=1;38;2;152;195;121:pi=38;2;229;192;123:so=38;2;198;120;221:bd=38;2;229;192;123:cd=38;2;229;192;123:su=1;38;2;224;108;117:sg=1;38;2;224;108;117:tw=1;38;2;97;175;239:ow=1;38;2;97;175;239:st=1;38;2;97;175;239:*.py=38;2;198;120;221:*.js=38;2;229;192;123:*.ts=38;2;97;175;239:*.go=38;2;86;182;194:*.rs=38;2;224;108;117:*.c=38;2;198;120;221:*.cpp=38;2;198;120;221:*.h=38;2;198;120;221:*.sh=38;2;152;195;121:*.zsh=38;2;152;195;121:*.md=38;2;171;178;191:*.pdf=38;2;224;108;117:*.txt=38;2;171;178;191:*.json=38;2;229;192;123:*.yaml=38;2;229;192;123:*.yml=38;2;229;192;123:*.toml=38;2;229;192;123:*.ini=38;2;229;192;123:*.conf=38;2;229;192;123:*.png=38;2;198;120;221:*.jpg=38;2;198;120;221:*.jpeg=38;2;198;120;221:*.svg=38;2;198;120;221:*.webp=38;2;198;120;221:*.zip=38;2;209;154;102:*.gz=38;2;209;154;102:*.tar=38;2;209;154;102:*.7z=38;2;209;154;102:*.xz=38;2;209;154;102:*.swp=38;2;92;99;112:*.bak=38;2;92;99;112'
export EZA_COLORS="reset:${LS_COLORS}:sc=38;2;198;120;221:im=38;2;198;120;221:vi=38;2;198;120;221:mu=38;2;198;120;221:do=38;2;171;178;191:co=38;2;209;154;102:cr=38;2;86;182;194:cm=38;2;92;99;112:tm=38;2;92;99;112:ur=38;2;97;175;239:uw=38;2;229;192;123:ux=38;2;152;195;121:ue=38;2;152;195;121:gr=38;2;97;175;239:gw=38;2;229;192;123:gx=38;2;152;195;121:tr=38;2;86;182;194:tw=38;2;229;192;123:tx=38;2;152;195;121:uu=38;2;171;178;191:gu=38;2;97;175;239:un=38;2;224;108;117:gn=38;2;97;175;239:da=38;2;92;99;112:sn=38;2;97;175;239:sb=38;2;86;182;194:hd=1;38;2;171;178;191:xx=38;2;92;99;112:lp=38;2;86;182;194:ga=38;2;152;195;121:gm=38;2;229;192;123:gd=38;2;224;108;117:gv=38;2;198;120;221"

ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#5c6370'
if (( ${+ZSH_HIGHLIGHT_STYLES} )); then
    ZSH_HIGHLIGHT_STYLES[default]='fg=#abb2bf'
    for style in command builtin alias function arg0; do
        ZSH_HIGHLIGHT_STYLES[$style]='fg=#4d8fcc,bold'
    done
    unset style
    ZSH_HIGHLIGHT_STYLES[path]='fg=#98c379,underline'
    ZSH_HIGHLIGHT_STYLES[path_prefix]='fg=#98c379'
    ZSH_HIGHLIGHT_STYLES[path_pathseparator]='fg=#98c379'
    ZSH_HIGHLIGHT_STYLES[path_prefix_pathseparator]='fg=#98c379'
    ZSH_HIGHLIGHT_STYLES[single-hyphen-option]='fg=#c678dd'
    ZSH_HIGHLIGHT_STYLES[double-hyphen-option]='fg=#c678dd'
    ZSH_HIGHLIGHT_STYLES[single-quoted-argument]='fg=#98c379'
    ZSH_HIGHLIGHT_STYLES[double-quoted-argument]='fg=#98c379'
    ZSH_HIGHLIGHT_STYLES[dollar-quoted-argument]='fg=#98c379'
    ZSH_HIGHLIGHT_STYLES[dollar-double-quoted-argument]='fg=#d19a66'
    ZSH_HIGHLIGHT_STYLES[assign]='fg=#d19a66'
    ZSH_HIGHLIGHT_STYLES[globbing]='fg=#c678dd'
    ZSH_HIGHLIGHT_STYLES[history-expansion]='fg=#c678dd'
    ZSH_HIGHLIGHT_STYLES[comment]='fg=#5c6370'
    ZSH_HIGHLIGHT_STYLES[unknown-token]='fg=#5c6370,underline'
    ZSH_HIGHLIGHT_STYLES[redirection]='fg=#c678dd'
    ZSH_HIGHLIGHT_STYLES[commandseparator]='fg=#c678dd,bold'
fi

zstyle ':completion:*' matcher-list '' 'm:{a-zA-Z}={A-Za-z}'
zstyle ':completion:*' use-cache on
zstyle ':completion:*' cache-path "$HOME/.cache/zsh/completion"
zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}
zstyle ':completion:*:descriptions' format '%F{#3e4452}──%f %F{#5c6370}%B%d%b%f %F{#3e4452}──%f'
zstyle ':completion:*:local-directories' format '%F{#3e4452}──%f %F{#5c6370}%B%d%b%f %F{#3e4452}──%f'
zstyle ':completion:*:warnings' format '%F{#e06c75}Aucun résultat : %d%f'
zstyle ':completion:*' group-name ''
zstyle ':completion:*' verbose yes
zstyle ':completion:*:*:*:*:directories' list-colors '=*=1;38;2;97;175;239'
zstyle ':completion:*:*:*:*:files' list-colors ${(s.:.)LS_COLORS}
[[ -d "$HOME/.cache/zsh/completion" ]] || mkdir -p "$HOME/.cache/zsh/completion"

if [[ -t 0 && -t 1 && -t 2 && -r "$HOME/.config/uramix/fzf.zsh" ]] && (( $+commands[fzf] )); then
    export FZF_DEFAULT_OPTS='--height=45% --layout=reverse --border=rounded --info=inline --color=bg:#1e1f21,bg+:#2c313a,fg:#abb2bf,fg+:#ffffff,hl:#61afef,hl+:#7dcfff,pointer:#c678dd,marker:#e5c07b,border:#3e4452,prompt:#61afef,info:#5c6370,header:#5c6370'
    export FZF_CTRL_T_OPTS='--walker-skip .git,node_modules,.venv,venv,__pycache__,miniconda3,.cache --prompt="Fichier > "'
    export FZF_ALT_C_OPTS='--walker-skip .git,node_modules,.venv,venv,__pycache__,miniconda3,.cache --prompt="Dossier > "'
    export FZF_CTRL_R_OPTS='--prompt="Historique > " --no-multi'
    source "$HOME/.config/uramix/fzf.zsh"
fi

bindkey '^I' expand-or-complete
bindkey '^[[1;3C' forward-word
bindkey '^[[1;5C' forward-word
bindkey '^[f' forward-word
bindkey '^[.' insert-last-word

if (( $+commands[eza] )); then
    alias ls='eza --icons=always --group-directories-first --color=always --classify --width=100'
    alias ll='eza -lah --icons=always --group-directories-first --color=always'
    alias la='eza -a --icons=always --group-directories-first --color=always --classify'
    alias lsg='eza -lah --icons=always --git --group-directories-first --color=always'
    alias lt='eza --tree --level=2 --icons=always --group-directories-first --color=always'
fi
