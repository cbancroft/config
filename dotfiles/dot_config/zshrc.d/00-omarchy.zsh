# On Omarchy, use the omarchy-zsh package for options, completion, aliases and
# tool init. Everywhere else the fallback fragments (10, 20, 30, 40, 91, 98)
# provide a trimmed copy of the same setup.
typeset -gi _omz=0
[[ -z ${ZSH_NO_OMARCHY:-} && -r /usr/share/omarchy-zsh/shell/all ]] && _omz=1

(( _omz )) || return 0

source /usr/share/omarchy-zsh/shell/zoptions
source /usr/share/omarchy-zsh/shell/all
