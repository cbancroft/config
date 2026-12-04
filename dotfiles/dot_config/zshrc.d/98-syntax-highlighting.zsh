# Fallback only (omarchy-zsh loads it from zoptions). Keep this near the end so
# it sees every ZLE widget defined before it.
(( _omz )) && return 0

# Arch path, then Debian/Ubuntu path
for f in /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh \
	/usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh; do
	[[ -f $f ]] && { source $f; break; }
done
unset f
