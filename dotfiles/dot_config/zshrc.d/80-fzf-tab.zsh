# fzf-tab: Tab completion through fzf (https://github.com/Aloxaf/fzf-tab)
# Cloned by chezmoi (.chezmoiexternal.toml.tmpl) into ~/.local/share/zsh/plugins/fzf-tab.
[[ -f ~/.local/share/zsh/plugins/fzf-tab/fzf-tab.plugin.zsh ]] || return 0
(( $+commands[fzf] )) || return 0

# fzf-tab wraps whatever Tab is bound to when it loads. fzf has already bound
# Tab to fzf-completion, which (below) hands off to fzf-tab: wrapping it would
# loop forever ("job table full or recursion limit exceeded"). Give fzf-tab
# zsh's built-in completion to wrap instead.
bindkey '^I' expand-or-complete
source ~/.local/share/zsh/plugins/fzf-tab/fzf-tab.plugin.zsh

zstyle ':completion:*' menu no                      # fzf-tab replaces the zsh menu
zstyle ':completion:*:descriptions' format '[%d]'   # enables group headers / switching
zstyle ':completion:*:git-checkout:*' sort false
zstyle ':fzf-tab:*' switch-group '<' '>'
zstyle ':fzf-tab:*' use-fzf-default-opts yes
# Preview directories when completing cd and zoxide's z/zi
zstyle ':fzf-tab:complete:(cd|z|zi|__zoxide_z|__zoxide_zi):*' fzf-preview \
	'eza -1 --color=always --icons=auto --group-directories-first $realpath'

# Tab goes to fzf's widget so `**<Tab>` still works; anything else falls
# through to fzf-tab. On Omarchy, zoptions re-binds Tab on every prompt via
# this function, so it is overridden rather than calling bindkey once.
fzf_default_completion=fzf-tab-complete
_omarchy-bind-tab-completion() {
	if (( $+widgets[fzf-completion] )); then
		bindkey '^I' fzf-completion
	else
		bindkey '^I' fzf-tab-complete
	fi
}
_omarchy-bind-tab-completion

# zoxide: `z <partial><Tab>` completes local directories via fzf-tab;
# `z foo<Space><Tab>` opens zoxide's fzf picker over its database; `zi` picks
# interactively.

# fzf-tab hides the cursor while completing and shows it again when done. If a
# completion is interrupted or errors out, it stays hidden, so show it at every
# prompt. Only DECTCEM (?25h): terminfo's cnorm can also reset cursor blinking.
autoload -Uz add-zsh-hook
_show_cursor() { print -n '\e[?25h' }
add-zsh-hook precmd _show_cursor
