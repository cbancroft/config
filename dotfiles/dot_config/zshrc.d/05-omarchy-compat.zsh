# Omarchy only: brings omarchy-zsh up to parity with Omarchy's bash defaults.
(( _omz )) || return 0

# Brings omarchy-zsh up to parity with Omarchy's current bash defaults
# (/usr/share/omarchy/default/bash/). The omarchy-zsh package ships an older
# snapshot of the shared config, so this fills the gaps. Sourced from ~/.zshrc.
# Once omarchy-zsh catches up, entries here can be deleted.

# --- Environment -------------------------------------------------------------
# omarchy-zsh forces EDITOR=nvim; Omarchy's default opens your chosen editor.
export EDITOR="omarchy-launch-editor --inline"
export SUDO_EDITOR="$EDITOR"
# Lets terminal programs (gh etc.) open URLs detached from the terminal.
export BROWSER="${BROWSER:-omarchy-launch-browser}"

# --- Aliases (match Omarchy's bash aliases) ----------------------------------
alias o='omarchy'
alias a='omarchy-agent --inline'
alias h='herdr'
alias c='opencode --auto'
alias cx='printf "\033[2J\033[3J\033[H" && claude --permission-mode auto'
alias cy='codex --approve-for-me'
alias ca='agy --dangerously-skip-permissions'
alias mup='MISE_MINIMUM_RELEASE_AGE=0 mise up'

if [[ "$TERM" == "xterm-kitty" ]]; then
  alias ff="fzf --preview 'case \$(file --mime-type -b {}) in image/*) kitty icat --clear --transfer-mode=memory --stdin=no --place=\${FZF_PREVIEW_COLUMNS}x\${FZF_PREVIEW_LINES}@0x0 {} ;; *) bat --style=numbers --color=always {} ;; esac'"
fi
# EDITOR contains a space, so split it explicitly (zsh doesn't word-split).
unalias eff 2>/dev/null
eff() { local file; file=$(ff) && [[ -n $file ]] && ${=EDITOR} "$file" "$@"; }

# --- Agent-account wrappers stay first on PATH --------------------------------
# mise's hooks rewrite PATH on every prompt and cd; Omarchy's bash init puts
# ~/.local/state/omarchy/agent-accounts/bin back in front afterwards so
# `claude`/`codex` follow account switches. Same here.
_omarchy_prioritize_agent_accounts_path() {
  local dir="$HOME/.local/state/omarchy/agent-accounts/bin"
  [[ -d $dir ]] || return 0
  path=("$dir" ${path:#$dir})
}
autoload -Uz add-zsh-hook
add-zsh-hook precmd _omarchy_prioritize_agent_accounts_path
add-zsh-hook chpwd _omarchy_prioritize_agent_accounts_path
_omarchy_prioritize_agent_accounts_path

# --- Window title shows the running command (as Omarchy's bash does) ---------
if [[ ${TERM:-} != dumb && ${TERM:-} != linux ]]; then
  _omarchy_set_title() { local cmd=${1%%[[:space:]]*}; print -n "\e]2;${cmd##*/}\a"; }
  add-zsh-hook preexec _omarchy_set_title
fi

# --- Helper functions omarchy-zsh doesn't ship -------------------------------
# herdr layouts (hdl, hds, hdlm, hsl) and tab auto-naming. These are written for
# bash, so load them under ksh emulation (0-based arrays, word splitting), which
# sticks to the functions they define. They track Omarchy updates automatically.
if [[ -r $OMARCHY_PATH/default/bash/fns/herdr ]] && (( $+commands[herdr] )); then
  emulate ksh -c 'source "$OMARCHY_PATH/default/bash/fns/herdr"'
  (( $+functions[_herdr_tab_name] )) && add-zsh-hook precmd _herdr_tab_name
fi

# rsync-on-change watchers: rsw starts one, lsw lists, dsw stops.
rsw() {
  (( $# != 2 )) && echo "Usage: rsw <source> <destination>" && return 1
  local src="${1%/}" dest="$2"
  local sockets="${XDG_RUNTIME_DIR:-$HOME/.ssh/sockets}"
  mkdir -p "$sockets"
  local rsh="ssh -o ControlMaster=auto -o ControlPath=$sockets/rsw-%r@%h:%p -o ControlPersist=yes"
  setsid --fork env RSYNC_RSH="$rsh" bash -c 'rsync -a "$1/" "$2"; while inotifywait -r -q -e modify,create,delete,move "$1"; do rsync -a "$1/" "$2"; done' rsw-watch "$src" "$dest" >/dev/null 2>&1
  echo "Watching $src -> $dest"
}

lsw() {
  local pid found=0
  local -a args
  for pid in $(pgrep -f 'rsw-watch '); do
    [[ -r /proc/$pid/cmdline ]] || continue
    args=("${(@0)$(</proc/$pid/cmdline)}")
    local i=${args[(i)rsw-watch]}
    if (( i + 2 <= $#args )); then
      echo "$pid: ${args[i+1]} -> ${args[i+2]}"
      found=1
    fi
  done
  (( found )) || echo "No active watches"
}

dsw() {
  local pid found=0
  for pid in $(pgrep -f 'rsw-watch '); do
    kill -- -"$pid" 2>/dev/null && echo "Stopped watch (pid $pid)" && found=1
  done
  (( found )) || echo "No active watches"
}

# ssh wrapper: restores the terminal and reconnects when an interactive session
# drops (port of Omarchy's bash fns/ssh-reconnect).
ssh() {
  local rc started=$SECONDS
  command ssh "$@"
  rc=$?

  [[ -t 1 ]] || return $rc
  _ssh_disarm

  if (( rc != 255 )) || [[ ! -t 0 ]] || ! _ssh_interactive "$@" ||
    (( SECONDS - started < 30 )); then
    return $rc
  fi

  (
    while true; do
      echo "Connection lost. Reconnecting (Ctrl-C to stop)..."
      sleep 2
      command ssh "$@"
      rc=$?
      _ssh_disarm
      (( rc != 255 )) && exit $rc
    done
  )
}

_ssh_disarm() {
  printf '\e[?1000l\e[?1002l\e[?1003l\e[?1006l\e[?1004l\e[?1049l\e[?25h'
}

# True for an interactive session: a destination and no remote command.
_ssh_interactive() {
  local value_opts="BbcDEeFIiJLlmOoPpQRSWw"
  local -a ssh_args=("$@")
  local arg letters i dest="" opts_done=""

  while (($#)); do
    arg="$1"
    shift
    if [[ -z $opts_done && $arg == "--" ]]; then
      opts_done=1
    elif [[ -z $opts_done && $arg == -?* ]]; then
      letters="${arg#-}"
      for (( i = 0; i < ${#letters}; i++ )); do
        if [[ $value_opts == *"${letters:$i:1}"* ]]; then
          (( i == ${#letters} - 1 )) && shift
          break
        fi
      done
    elif [[ -z $dest ]]; then
      dest="$arg"
    else
      return 1
    fi
  done

  [[ -n $dest ]] || return 1

  local resolved
  resolved=$(command ssh -G "${ssh_args[@]}" 2>/dev/null) || return 1
  ! grep -i '^remotecommand ' <<<"$resolved" | grep -qvi '^remotecommand none$'
}
