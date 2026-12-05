# Using these dotfiles on Omarchy

The chezmoi source tree (`dotfiles/`, selected by `.chezmoiroot`) was built for a
HyDE-style Hyprland setup. Applying all of it on an [Omarchy](https://omarchy.org/)
machine would overwrite Omarchy's own configs:

- `~/.config/{hypr,waybar,kitty,rofi,dunst,swaylock,wlogout,...}`, `~/.config/starship.toml`
- `~/.zshrc`, `~/.gitconfig`, `~/bin/*`, `~/.local/share/{dolphin,kio,kxmlgui5}`
- `.chezmoiscripts/arch/*`, which install packages, edit `/etc/pacman.conf`, configure sddm and apply HyDE themes
- `.chezmoiexternal.toml.tmpl`, which downloads tmux tpm into `~/.config/tmux/plugins/tpm`

On Omarchy, chezmoi therefore runs in **allowlist mode**: it ignores everything by default and
only manages the paths you opt in: `~/.config/nvim`, the zsh setup described in
[zsh on Omarchy and elsewhere](#zsh-on-omarchy-and-elsewhere), and tmux + tms
([tms.md](tms.md)). The repo's `tmux.conf` replaces Omarchy's default one (prefix `C-b`, not
`C-Space`).

## How it works

### Allowlist in `dotfiles/.chezmoiignore`

```
{{- if stat "/usr/share/omarchy" }}
*
.*
.config/**
.local/**
.chezmoiscripts/**
!.config
!.config/nvim
!.config/nvim/**
!.config/tmux
!.config/tmux/**
!.config/tms
!.config/tms/**
!.zshrc
!.zshenv
!.config/zshrc.d
!.config/zshrc.d/**
!.config/starship.toml
!.local
!.local/share
!.local/share/zsh
!.local/share/zsh/**
{{- end }}
```

- `.chezmoiignore` is a template. `stat "/usr/share/omarchy"` is true only on Omarchy
  machines, where the omarchy package installs that directory. On any other machine the
  file renders empty and everything applies as before.
- chezmoi matches these patterns against **target** paths (`.config/nvim`), not source
  paths (`dot_config/nvim`).
- A `!` pattern takes priority over the plain patterns, so `!.config/nvim/**` wins over
  `.config/**`.
- `*` and `.*` don't match across `/`, so they only cover top-level entries in `~`. The
  subdirectory patterns use `**`. A single `.config/*` isn't enough, because chezmoi checks
  externals against their full path (`.config/tmux/plugins/tpm`).
- `.chezmoiscripts/**` keeps the Arch/HyDE `run_onchange_*` scripts out entirely.
- The ignore file applies to every chezmoi command (`apply`, `diff`, `status`, `update`, `managed`),
  so a plain `chezmoi apply` is safe without passing target arguments.
- The tpm external lands under `.config/tmux/`, which is allowlisted. The scripts that install
  tmux plugins don't run on Omarchy: press `prefix I` in tmux once after the first apply.

### Guarding the scripts (second layer)

On top of the ignore rule, each `.chezmoiscripts/arch/*.tmpl` script begins with:

```
{{- if and (eq .osid "linux-arch") (not (stat "/usr/share/omarchy")) -}}
```

A script whose template renders empty is skipped. Omarchy's `/etc/os-release` reports
`ID=omarchy`, so `.osid` is `linux-omarchy` and the first check already fails. The `stat`
check is a second safeguard in case an Omarchy machine ever reports `ID=arch`.

## First-time setup on an Omarchy machine

```bash
omarchy pkg add chezmoi
chezmoi init --source ~/git/cbancroft-config   # prompts for email via .chezmoi.yaml.tmpl

# Check what chezmoi will manage before touching anything
chezmoi managed                                # expect only .config and .config/nvim/...
chezmoi managed --include=scripts,externals    # expect nothing
chezmoi apply --dry-run --verbose              # expect only ~/.config/nvim changes

# Back up and review the existing nvim config
cp -a ~/.config/nvim ~/.config/nvim.bak.$(date +%s)
chezmoi diff ~/.config/nvim
# Pull anything worth keeping into the repo first, e.g.:
#   chezmoi add ~/.config/nvim/after/lsp/clang.lua

chezmoi apply
```

chezmoi doesn't delete files that exist in `~/.config/nvim` but not in the repo. To make the
target match the repo exactly, either remove the stale files yourself or rename the source dir
to `dotfiles/dot_config/exact_nvim`. With `exact_`, chezmoi deletes any unmanaged files in that
directory, so only rename it after you've reviewed the diff.

## zsh on Omarchy and elsewhere

`~/.zshrc` only loads `~/.config/zshrc.d/*.zsh` in order. `00-omarchy.zsh` sets `_omz=1` when
the `omarchy-zsh` package is installed (`/usr/share/omarchy-zsh/shell/all`) and sources its
`zoptions` and `all`. The other fragments come in three kinds:

| Kind | Fragments | Runs |
|---|---|---|
| Omarchy only | `00-omarchy`, `05-omarchy-compat` | when `_omz=1` |
| Fallback only | `10-locale`, `20-options`, the fallback half of `30-exports`, `40-tools`, `91-omarchy-aliases`, `95-fnm`, `98-syntax-highlighting` | when `_omz=0` |
| Shared | `15-fpath`, `25-personal-options`, `30-exports` (personal half), `70-completion`, `75-tms`, `80-fzf-tab`, `85-path`, `90-aliases`, `99-post` | always |

- **The fallback fragments** hold a trimmed copy of omarchy-zsh's `zoptions`, `inits`, `aliases` and
  `fns`, so non-Omarchy machines get the same basic shell. On HyDE/Arch machines the tools come from
  `.chezmoidata/packages.yaml` (zsh, starship, zoxide, fzf, bat, fd, eza, mise, zsh-syntax-highlighting, fnm).
- **Node**: on Omarchy, mise manages Node (`~/.config/mise/config.toml`). Elsewhere, `95-fnm.zsh`
  loads fnm, which switches versions on `cd` from `.node-version`/`.nvmrc` files. Don't
  configure node in mise on those machines too, or the two will fight over PATH.
- **`05-omarchy-compat.zsh`** brings omarchy-zsh up to date with Omarchy's current bash defaults
  (EDITOR, aliases, herdr/rsw/ssh helpers). Delete entries from it as the package catches up.
- **`~/.zshenv`** loads Omarchy's `env-bootstrap` when present (PATH, agent-account wrappers, mise
  shims) and `~/.cargo/env`, for non-interactive shells too.
- **fzf-tab** is a `git-repo` external at `~/.local/share/zsh/plugins/fzf-tab`, refreshed weekly.
- **`starship.toml`** is Omarchy's stock minimal prompt, used on every machine.

To test the fallback on an Omarchy machine: `ZSH_NO_OMARCHY=1 zsh -l`.

## Adding another app

1. Add the target to the allowlist in `dotfiles/.chezmoiignore`:
   ```
   !.config/kitty
   !.config/kitty/**
   ```
   For a top-level dotfile, add just the name, e.g. `!.zshrc`. For a dir under `~/.local`,
   add `!.local`, `!.local/share`, `!.local/share/<app>` and `!.local/share/<app>/**`.
2. Check what changes before you apply:
   ```bash
   chezmoi managed
   chezmoi diff
   chezmoi apply
   ```

If the app's config in this repo is HyDE-specific (hypr, waybar and similar), don't
allowlist it. Customize Omarchy's own config under `~/.config/` instead.
