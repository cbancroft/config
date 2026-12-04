# Fallback only: trimmed copy of omarchy-zsh's shell/zoptions.
(( _omz )) && return 0

bindkey -e
setopt COMBINING_CHARS

# History
HISTFILE=~/.zsh_history
HISTSIZE=32768
SAVEHIST=32768
setopt APPEND_HISTORY SHARE_HISTORY
setopt HIST_IGNORE_DUPS HIST_IGNORE_ALL_DUPS HIST_IGNORE_SPACE
setopt HIST_REDUCE_BLANKS HIST_VERIFY

# Navigation, globbing, misc
setopt AUTO_CD CHASE_LINKS EXTENDED_GLOB INTERACTIVE_COMMENTS
unsetopt BEEP

# Let mise shims take effect immediately
setopt NO_HASH_CMDS NO_HASH_DIRS

# Arrow keys search history matching the current input
bindkey "^[[A" history-search-backward
bindkey "^[[B" history-search-forward
bindkey "^[[C" forward-char
bindkey "^[[D" backward-char

# Shift-Tab cycles completions backwards
bindkey '^[[Z' reverse-menu-complete

# Completion (runs before 40-tools.zsh so zoxide/fzf can register completions)

setopt COMPLETE_IN_WORD ALWAYS_TO_END AUTO_LIST LIST_AMBIGUOUS AUTO_MENU
unsetopt MENU_COMPLETE BASH_AUTO_LIST

autoload -Uz compinit
compinit -i
zmodload zsh/complist

zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|=* l:|=*'
zstyle ':completion:*' menu select
if [[ -z $LS_COLORS ]] && (( $+commands[dircolors] )); then
	eval "$(dircolors -b)"
fi
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' list-prompt ''
zstyle ':completion:*' select-prompt ''
zstyle ':completion:*' match-hidden-files off
bindkey -M menuselect '^[[Z' reverse-menu-complete
