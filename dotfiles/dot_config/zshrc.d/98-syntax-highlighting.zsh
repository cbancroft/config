# Fallback only (omarchy-zsh loads it from zoptions). Keep this near the end so
# it sees every ZLE widget defined before it.
(( _omz )) && return 0

[[ -f /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]] &&
	source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
