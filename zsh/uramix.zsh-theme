# Uramix: prompt with rounded pill badge + lambda icon.
autoload -Uz add-zsh-hook
unsetopt PROMPT_SUBST
setopt PROMPT_PERCENT
typeset -g _uramix_started=-1

_uramix_preexec() { _uramix_started=$SECONDS; }

_uramix_git() {
    local dir=$PWD gitdir='' head='' line=''
    REPLY=''
    while true; do
        if [[ -d "$dir/.git" ]]; then
            gitdir="$dir/.git"
            break
        elif [[ -f "$dir/.git" ]]; then
            IFS= read -r line < "$dir/.git"
            [[ $line == 'gitdir: '* ]] || return 0
            gitdir=${line#gitdir: }
            [[ $gitdir == /* ]] || gitdir="$dir/$gitdir"
            break
        fi
        [[ $dir == / ]] && return 0
        dir=${dir:h}
    done
    [[ -r "$gitdir/HEAD" ]] || return 0
    IFS= read -r head < "$gitdir/HEAD"
    if [[ $head == 'ref: refs/heads/'* ]]; then
        REPLY=${head#ref: refs/heads/}
    else
        REPLY="@${head[1,8]}"
    fi
    REPLY=${REPLY//\%/%%}
}

_uramix_precmd() {
    local exit_code=$? elapsed=0 env_name='' git_label='' extras='' display_dir=''
    (( _uramix_started >= 0 )) && elapsed=$(( SECONDS - _uramix_started ))
    _uramix_started=-1
    _uramix_git
    [[ -n $REPLY ]] && git_label="  %F{#5c6370}%f %F{#c678dd}${REPLY}%f"
    if [[ -n $VIRTUAL_ENV ]]; then
        env_name=${VIRTUAL_ENV:t}
    elif [[ -n $CONDA_DEFAULT_ENV && $CONDA_DEFAULT_ENV != base ]]; then
        env_name=$CONDA_DEFAULT_ENV
    fi
    [[ -n $env_name ]] && extras+="  %F{#98c379}${env_name//\%/%%}%f"
    (( elapsed >= 2 )) && extras+="  %F{#e5c07b}${elapsed}s%f"
    (( exit_code )) && extras+="  %F{#e06c75}${exit_code}%f"
    [[ -n $SSH_CONNECTION ]] && extras+=' %F{#e5c07b}ssh:%m%f'
    display_dir='%B%F{#7dcfff}%~%b%f'
    PROMPT=$'\n''%F{#2b2d3a}%K{#2b2d3a} %F{#61afef}󰛕 %B%F{#e2e4eb}%n%b %k%F{#2b2d3a}%f  '"${display_dir}${git_label}${extras}"$'\n''%F{#3e4452}╰─%f %(?.%F{#98c379}.%F{#e06c75})❯%f '
    RPROMPT=''
}

add-zsh-hook -d preexec _uramix_preexec
add-zsh-hook -d precmd _uramix_precmd
add-zsh-hook preexec _uramix_preexec
add-zsh-hook precmd _uramix_precmd
PROMPT=$'\n''%F{#2b2d3a}%K{#2b2d3a} %F{#61afef}󰛕 %B%F{#e2e4eb}%n%b %k%F{#2b2d3a}%f  %B%F{#7dcfff}%~%b%f'$'\n%F{#3e4452}╰─%f %F{#98c379}❯%f '
