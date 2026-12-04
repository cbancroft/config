# Node versions via fnm (https://github.com/Schniz/fnm), off Omarchy only:
# on Omarchy, mise manages Node (~/.config/mise/config.toml), and running two
# managers would fight over which `node` is first on PATH.
(( _omz )) && return 0
(( $+commands[fnm] )) || return 0

# --use-on-cd switches versions when entering a directory with .node-version
# or .nvmrc (searching parent directories too).
eval "$(fnm env --use-on-cd --version-file-strategy=recursive --shell zsh)"
