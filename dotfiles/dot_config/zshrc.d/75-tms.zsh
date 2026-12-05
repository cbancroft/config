# tms (tmux-sessionizer): projects as tmux sessions. See docs/tms.md.
(( $+commands[tms] )) || return 0

source <(COMPLETE=zsh tms)

# Ctrl-f: pick a project and open it as a tmux session (attaches when outside
# tmux, switches when inside)
_tms_widget() {
	zle push-input
	BUFFER=tms
	zle accept-line
}
zle -N _tms_widget
bindkey '^F' _tms_widget
