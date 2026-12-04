# Personal completion functions. Must be on fpath before compinit runs:
# the fallback runs compinit in 20-options.zsh; on Omarchy, zoptions has
# already run it, so re-run it only when this directory exists.
if [[ -d ~/.config/zsh/completion ]]; then
	fpath=(~/.config/zsh/completion $fpath)
	(( _omz )) && compinit -i
fi
