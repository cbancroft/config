# Fallback only: subset of omarchy-zsh's shell/aliases and shell/fns.
(( _omz )) && return 0

# File system
if (( $+commands[eza] )); then
	alias ls='eza -lh --group-directories-first --icons=auto'
	alias lsa='ls -a'
	alias lt='eza --tree --level=2 --long --icons --git'
	alias lta='lt -a'
fi

# Fuzzy find
if (( $+commands[fzf] )); then
	alias ff="fzf --preview 'bat --style=numbers --color=always {}'"
	eff() { local file; file=$(ff) && [[ -n $file ]] && ${=EDITOR} "$file" "$@"; }
fi

# cd falls back to zoxide when the argument isn't a directory
if (( $+commands[zoxide] )); then
	alias cd="zd"
	zd() {
		if (( $# == 0 )); then
			builtin cd ~ || return
		elif [[ -d $1 ]]; then
			builtin cd "$1" || return
		else
			if ! z "$@"; then
				echo "Error: Directory not found"
				return 1
			fi
			printf "\U000F17A9 "
			pwd
		fi
	}
fi

open() ( xdg-open "$@" >/dev/null 2>&1 & )

# Directories
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'

# Tools
alias d='docker'
alias t='tmux attach || tmux new -s Work'
n() { if (( $# == 0 )); then command nvim . ; else command nvim "$@"; fi; }

# Git
alias g='git'
alias gcm='git commit -m'
alias gcam='git commit -a -m'
alias gcad='git commit -a --amend'

# Compression
compress() { tar -czf "${1%/}.tar.gz" "${1%/}"; }
alias decompress="tar -xzf"

# Worktrees: ga <branch> creates ../<repo>--<branch>; gd removes the current one
ga() {
	[[ -z $1 ]] && { echo "Usage: ga [branch name]"; return 1; }
	local branch="$1"
	local base="${PWD##*/}"
	local wt_path="../${base}--${branch//\//-}"
	git worktree add -b "$branch" "$wt_path" || return 1
	(( $+commands[mise] )) && mise trust "$wt_path"
	cd "$wt_path" || return 1
}

gd() {
	if (( $+commands[gum] )); then
		gum confirm "Remove worktree and branch?" || return 0
	else
		read -q "?Remove worktree and branch? [y/N] " || { echo; return 0; }
		echo
	fi
	local cwd="$PWD" worktree="${PWD##*/}" root branch
	root="${worktree%%--*}"
	# Protect against nuking a directory that isn't a worktree
	if [[ $root != "$worktree" ]]; then
		branch=$(git branch --show-current 2>/dev/null)
		cd "../$root" || return 1
		git worktree remove "$cwd" --force || return 1
		[[ -n $branch ]] && git branch -D "$branch"
	fi
}

# SSH port forwarding: fip <host> <ports...>, dip <ports...>, lip
fip() {
	(( $# < 2 )) && echo "Usage: fip <host> <port1> [port2] ..." && return 1
	local host="$1" port
	shift
	for port in "$@"; do
		ssh -f -N -L "${port}:localhost:${port}" "$host" && echo "Forwarding localhost:$port -> $host:$port"
	done
}

dip() {
	(( $# == 0 )) && echo "Usage: dip <port1> [port2] ..." && return 1
	local port
	for port in "$@"; do
		pkill -f "ssh.*-L ${port}:localhost:${port}" && echo "Stopped forwarding port $port" || echo "No forwarding on port $port"
	done
}

lip() { pgrep -af "ssh.*-L [0-9]+:localhost:[0-9]+" || echo "No active forwards"; }
