# Using these dotfiles on Ubuntu (WSL2)

On Ubuntu (`osid` = `linux-ubuntu`, from `/etc/os-release`), chezmoi runs in **allowlist mode**,
like on Omarchy. Only the parts that make sense in a terminal-only environment are applied:

| Target | What |
|---|---|
| `~/.zshrc`, `~/.zshenv`, `~/.config/zshrc.d/` | zsh, using the non-Omarchy fallback path (see `chezmoi-omarchy.md`) |
| `~/.config/starship.toml` | Omarchy's minimal prompt |
| `~/.local/share/zsh/plugins/fzf-tab` | fzf-tab (git external) |
| `~/.config/nvim/` | Neovim config |
| `~/.config/tmux/`, `~/.config/tms/` | tmux (+ tpm external) and tms, see [tms.md](tms.md) |
| `~/.gitconfig` | git config, including the work identity and lfs filter |

Everything else (Hyprland, waybar, rofi, `~/bin` HyDE scripts, the Arch scripts) is ignored.
The allowlist is the `linux-ubuntu` block in `dotfiles/.chezmoiignore`.

## Packages

`dotfiles/.chezmoidata/packages.yaml` → `linux-ubuntu`:

- **`apt`**: system packages (zsh, tmux, build tools, python3-venv, git-lfs, keychain, ...).
- **`apt_optional`**: installed only if the Ubuntu release has them. `wslu` is here because
  Ubuntu 26.04 dropped it; without it `BROWSER=wslview` simply isn't set.
- **`mise`**: CLI tools installed globally with `mise use --global`, written to
  `~/.config/mise/config.toml`. Ubuntu's versions are missing or too old here: nvim must be
  0.12+ for `vim.pack`, and fzf must be 0.48+ for `fzf --zsh`. mise itself comes from its apt
  repository; its key is stored as `/etc/apt/keyrings/mise-archive-keyring.asc` (apt 3.x, in
  Ubuntu 26.04, ignores keyrings without a `.asc`/`.gpg` extension). Pin a tool with `tool@version`. Update everything with `mise up`.
- **`node`**: the Node version fnm installs and sets as its default (`lts` = latest LTS).

Two scripts in `dotfiles/.chezmoiscripts/ubuntu/` render only when `osid` is `linux-ubuntu`:

- **`run_onchange_before_00_ubuntu-install-pkgs.sh`** installs the apt packages, then mise and
  its tools, then Node via fnm, and makes zsh the login shell. It re-runs whenever
  `packages.yaml` changes.
- **`run_onchange_after_10_ubuntu-setup.sh`** generates the en_US.UTF-8 locale and installs the
  tmux plugins. Under WSL it also installs `win32yank.exe` into `~/.local/bin`, which nvim and
  tmux use for the Windows clipboard.

## WSL-specific behaviour

WSL is detected from the kernel release string (`microsoft`):

- **nvim** (`lua/options.lua`) and **tmux** (`tmux.conf`, via `if-shell`) copy through
  `win32yank.exe`.
- **`BROWSER=wslview`**, so URLs open in Windows.

## First-time setup

```bash
sudo apt-get update && sudo apt-get install -y git curl
sh -c "$(curl -fsLS get.chezmoi.io)" -- -b ~/.local/bin
~/.local/bin/chezmoi init --apply <repo-url>   # prompts for email
```

Then:

1. Restart WSL (`wsl --shutdown` from Windows) to start in zsh.
2. Set a Nerd Font in Windows Terminal.
3. Open nvim once so `vim.pack` installs the plugins and mason installs the LSP servers.

## Adding a package

Add it to the `apt` or `mise` list in `packages.yaml` and run `chezmoi apply`. The changed hash
re-runs the install script.

## catppuccin is pinned

The catppuccin tmux theme is not a tpm plugin. `.chezmoiexternal.toml.tmpl` unpacks a pinned
release (v2.3.2) into `~/.config/tmux/themes/catppuccin`, and `tmux.conf` sources it before
setting `status-left`/`status-right`, as v2 requires. v2 renamed most options, so upgrade by
changing the tag on purpose and checking the status bar. `.chezmoiremove` deletes the old
tpm copy (`~/.config/tmux/plugins/tmux`).

## tpm is a git clone

`.chezmoiexternal.toml.tmpl` clones tpm (`git-repo`) rather than unpacking an archive, because
tpm only treats a plugin folder with a `.git` as installed. On a machine where an older apply
unpacked the archive, remove `~/.config/tmux/plugins/tpm` once before the next `chezmoi apply`,
or the `git pull` on that folder fails.
