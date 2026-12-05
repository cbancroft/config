# Personal
[[ -f $HOME/.pythonrc ]] && export PYTHONSTARTUP=$HOME/.pythonrc

# Path to my second brain
export SECOND_BRAIN=$HOME/brain

if [[ -d $HOME/.pyenv ]]; then
	export PYENV_ROOT=$HOME/.pyenv
	path=("$PYENV_ROOT/bin" $path)
fi

# Shared fzf defaults (key bindings) for every fzf, including fzf-tab and zoxide
export FZF_DEFAULT_OPTS_FILE=$HOME/.config/fzf/fzfrc

# Fallback only: Omarchy's equivalents come from omarchy-zsh and 05-omarchy-compat.zsh
(( _omz )) && return 0

export EDITOR=nvim
export SUDO_EDITOR="$EDITOR"
export BAT_THEME=ansi
export MANROFFOPT="-c"
export MANPAGER="sh -c 'col -bx | bat -l man -p'"

# WSL: open URLs and files with Windows apps (wslu)
if [[ $(</proc/sys/kernel/osrelease) == *[Mm]icrosoft* ]] && (( $+commands[wslview] )); then
	export BROWSER=wslview
fi
