### Dependencies: zsh, git, neovim, fzf, fd, bat, eza, atuin, zoxide, direnv

### zinit Bootstrap
ZINIT_HOME="${XDG_DATA_HOME:-$HOME/.local/share}/zinit/zinit.git"
if [[ ! -d "$ZINIT_HOME" ]]; then
    mkdir -p "$(dirname "$ZINIT_HOME")"
    git clone https://github.com/zdharma-continuum/zinit.git "$ZINIT_HOME"
fi
source "$ZINIT_HOME/zinit.zsh"

### Plugins (only what fzf-tab needs)
zinit ice wait lucid blockf atpull'zinit creinstall -q .'
zinit light zsh-users/zsh-completions

zinit ice wait lucid atinit'ZINIT[COMPINIT_OPTS]=-C; zicompinit; zicdreplay'
zinit light Aloxaf/fzf-tab

### Palette
# Catppuccin Mocha
# c_fg='#cdd6f4'
# c_fg_hi='#bac2de'
# c_bg_hi='#313244'
# c_muted='#7f849c'
# c_subtle='#45475a'
# c_red='#f38ba8'
# c_green='#a6e3a1'
# c_yellow='#f9e2af'
# c_blue='#89b4fa'
# c_magenta='#f5c2e7'
# c_cyan='#94e2d5'
# export BAT_THEME='Catppuccin Mocha'

# One Dark Pro
c_fg='#abb2bf'
c_fg_hi='#dcdfe4'
c_bg_hi='#2c313a'
c_muted='#5c6370'
c_subtle='#3e4451'
c_red='#e06c75'
c_green='#98c379'
c_yellow='#e5c07b'
c_blue='#61afef'
c_magenta='#c678dd'
c_cyan='#56b6c2'
export BAT_THEME='TwoDark'

### Environment
export EDITOR="nvim"
export VISUAL="$EDITOR"
export MANPAGER='nvim +Man!'

export XDG_CONFIG_HOME="$HOME/.config"
export XDG_DATA_HOME="$HOME/.local/share"
export XDG_CACHE_HOME="$HOME/.cache"
export XDG_STATE_HOME="$HOME/.local/state"

typeset -U path
path=("$HOME/.local/bin" "$HOME/.cargo/bin" "$HOME/go/bin" "$HOME/.opencode/bin" $path)
export PATH

if [[ -z "$LS_COLORS" ]] && (( $+commands[dircolors] )); then
    eval "$(dircolors -b)"
fi

autoload -Uz colors && colors

### Completion
zstyle ':completion:*' menu no
zstyle ':completion:*' matcher-list \
    'm:{a-zA-Z}={A-Za-z}' \
    'r:|[._-]=* r:|=*' \
    'l:|=* r:|=*'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*:descriptions' format '[%d]'
zstyle ':completion:*:messages' format '%F{blue}%d%f'
zstyle ':completion:*:warnings' format '%F{red}%d%f'
zstyle ':completion:*' group-name ''
zstyle ':completion:*' squeeze-slashes true
zstyle ':completion:*' special-dirs true
zstyle ':completion:*' use-cache yes
zstyle ':completion:*' cache-path "${XDG_CACHE_HOME}/zsh/compcache"
zstyle ':completion:*:git-checkout:*' sort false
zstyle ':completion:*:*:kill:*:processes' list-colors '=(#b) #([0-9]#)*=0=01;31'

### Fzf-tab
zstyle ':fzf-tab:*' use-fzf-default-opts yes
zstyle ':fzf-tab:*' fzf-pad 4
zstyle ':fzf-tab:*' prefix ''

# Hex palette to truecolor escapes.
typeset -a _fzf_tab_groups
for _c in $c_blue $c_magenta $c_cyan $c_yellow $c_red $c_green; do
    _fzf_tab_groups+=($'\e'"[38;2;$((16#${_c[2,3]}));$((16#${_c[4,5]}));$((16#${_c[6,7]}))m")
done
zstyle ':fzf-tab:*' group-colors $_fzf_tab_groups
unset _c _fzf_tab_groups
zstyle ':fzf-tab:*' switch-group '<' '>'

# Previews: eza for dirs, bat for files.
zstyle ':fzf-tab:complete:(cd|z|zi|pushd|eza|ls):*' \
    fzf-preview 'eza -1 --color=always --group-directories-first $realpath'
zstyle ':fzf-tab:complete:(cat|bat|nvim|vim|less):*' \
    fzf-preview '[[ -d $realpath ]] && eza -1 --color=always $realpath || bat --color=always --style=numbers --line-range=:200 $realpath'
zstyle ':fzf-tab:complete:kill:argument-rest' \
    fzf-preview '[[ $group == "[process ID]" ]] && ps -o pid,user,%cpu,%mem,cmd -p $word'
zstyle ':fzf-tab:complete:kill:argument-rest' fzf-flags '--preview-window=down:3:wrap'
zstyle ':fzf-tab:complete:systemctl-*:*' fzf-preview 'SYSTEMD_COLORS=1 systemctl status $word'
zstyle ':fzf-tab:complete:git-(add|diff|restore):*' fzf-preview 'git diff --color=always $word'
zstyle ':fzf-tab:complete:git-log:*' fzf-preview 'git log --oneline --color=always $word'

### Keybindings
autoload -Uz edit-command-line
zle -N edit-command-line

bindkey '^[[1;5C' forward-word
bindkey '^[[1;5D' backward-word
bindkey '^[[H' beginning-of-line
bindkey '^[[F' end-of-line
bindkey '^[[3~' delete-char
bindkey '^H' backward-kill-word
bindkey '^[[3;5~' kill-word
bindkey '^X^E' edit-command-line

WORDCHARS='*?_[]~&;!#$%^(){}<>'

### FZF
export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git'
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_ALT_C_COMMAND='fd --type d --hidden --follow --exclude .git'

export FZF_DEFAULT_OPTS="
--height=50%
--layout=reverse
--border=rounded
--info=inline-right
--prompt='> '
--pointer='>'
--marker='+'
--scrollbar='|'
--color=fg:$c_fg,bg:-1,hl:$c_green
--color=fg+:$c_fg_hi,bg+:$c_bg_hi,hl+:$c_green:bold
--color=border:$c_green,label:$c_green,preview-border:$c_green
--color=prompt:$c_blue,query:$c_fg_hi,pointer:$c_green,marker:$c_yellow
--color=info:$c_muted,spinner:$c_magenta,header:$c_blue
--color=gutter:-1,scrollbar:$c_subtle,separator:$c_subtle
--bind=ctrl-j:down,ctrl-k:up
"
export FZF_CTRL_T_OPTS="--preview 'bat --color=always --style=numbers --line-range=:300 {}'"
export FZF_ALT_C_OPTS="--preview 'eza --tree --level=2 --color=always {}'"

(( $+commands[fzf] )) && source <(fzf --zsh)

### Atuin, replaces fzf Ctrl+R.
(( $+commands[atuin] )) && eval "$(atuin init zsh --disable-up-arrow)"

### History
HISTFILE="$HOME/.zsh_history"
HISTSIZE=100000
SAVEHIST=100000

setopt EXTENDED_HISTORY
setopt SHARE_HISTORY
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_SAVE_NO_DUPS
setopt HIST_FIND_NO_DUPS
setopt HIST_IGNORE_SPACE
setopt HIST_REDUCE_BLANKS
setopt HIST_VERIFY

### Shell options
setopt AUTO_CD
setopt AUTO_PUSHD
setopt PUSHD_IGNORE_DUPS
setopt PUSHD_SILENT
setopt EXTENDED_GLOB
setopt GLOB_DOTS
setopt NULL_GLOB
setopt INTERACTIVE_COMMENTS
setopt NO_BEEP
setopt NO_CLOBBER             # Use >| to overwrite.
setopt COMPLETE_IN_WORD
setopt ALWAYS_TO_END

### Aliases
[[ -f "$HOME/.aliases" ]] && source "$HOME/.aliases"

### Prompt
#PROMPT='%B%F{green}%n@%m%f%b:%B%F{green}%~%f%b$ ' # normal
PROMPT='%B%F{#989898}%n@%m%f%b:%B%F{#2fafff}%~%f%b$ ' # modus
#(( $+commands[starship] )) && eval "$(starship init zsh)"

### Direnv
(( $+commands[direnv] )) && eval "$(direnv hook zsh)"

### Zoxide
(( $+commands[zoxide] )) && eval "$(zoxide init zsh --cmd cd)"
