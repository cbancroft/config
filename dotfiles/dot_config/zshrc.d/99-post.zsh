(( $+commands[keychain] )) && [[ -f ~/.ssh/id_rsa ]] && eval "$(keychain --eval --quiet --agents ssh id_rsa)"
(( $+commands[pokemon-colorscripts] )) && pokemon-colorscripts --no-title -r 1,3,6
