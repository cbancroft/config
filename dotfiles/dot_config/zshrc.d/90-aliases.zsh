# Personal aliases (Omarchy's or the fallback's come first; these don't override them).

if (( $+commands[pacman] )); then
	if (( $+commands[yay] )); then
		aurhelper="yay"
	elif (( $+commands[paru] )); then
		aurhelper="paru"
	else
		aurhelper="sudo pacman"
	fi
	alias un="$aurhelper -Rns"   # uninstall package
	alias up="$aurhelper -Syu"   # update system/package/aur
	alias pl="$aurhelper -Qs"    # list installed package
	alias pa="$aurhelper -Ss"    # list available package
	alias pc="$aurhelper -Sc"    # remove unused cache
	alias po="$aurhelper -Qtdq | $aurhelper -Rns -"  # remove unused packages
fi

if (( $+commands[eza] )); then
	alias l='eza -lh --icons=auto'                                        # long list
	alias ll='eza -lha --icons=auto --sort=name --group-directories-first' # long list all
	alias ld='eza -lhD --icons=auto'                                      # long list dirs
fi

alias v='nvim'
alias vim='nvim'
(( $+commands[bat] )) && alias cat='bat --paging=never'

alias cm='chezmoi'
