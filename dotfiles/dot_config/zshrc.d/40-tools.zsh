# Fallback only: copy of omarchy-zsh's shell/inits.
(( _omz )) && return 0

(( $+commands[mise] )) && eval "$(mise activate zsh)"
(( $+commands[starship] )) && eval "$(starship init zsh)"
(( $+commands[zoxide] )) && eval "$(zoxide init zsh)"
(( $+commands[try] )) && eval "$(try init ~/Work/tries)"

# fzf key bindings (Ctrl-R, Ctrl-T, Alt-C) and `**<Tab>` completion
(( $+commands[fzf] )) && source <(fzf --zsh)
