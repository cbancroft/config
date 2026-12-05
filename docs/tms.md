# tms: projects as tmux sessions

[tms](https://github.com/jrmoulton/tmux-sessionizer) (tmux-sessionizer) finds the git repos
under your project folders and opens each one as its own tmux session. It replaces the old
`ta`, `tmux-sessionizer`, `tmux-windowizer` and `tmux-cht.sh` scripts.

Installed with mise as `cargo:tmux-sessionizer` (built from source; there is no linux-arm64
release binary). On Ubuntu the install script does this. On Omarchy, run it once by hand:
`mise use -g cargo:tmux-sessionizer`.

## Keys

| Where | Key | Does |
|---|---|---|
| zsh | `Ctrl-f` | `tms`: pick a project and attach to (or switch to) its session |
| tmux | `prefix C-o` | `tms` in a popup |
| tmux | `prefix C-j` | `tms switch`: running sessions, with a preview |
| tmux | `prefix C-w` | `tms windows`: windows in this session, with a preview |
| tmux | `prefix C-k` | `tms kill`: kill this session (after a prompt) and jump to `default_session` |
| tmux | `prefix C-r` | `tms refresh`: add windows for git worktrees created since the session opened |
| tmux | `Alt-1` … `Alt-4` | `tms marks 0` … `3`: jump straight to a marked project |
| tmux | `prefix (` / `)` | previous / next session |

The prefix is `C-b`. Keys are in `dotfiles/dot_config/tmux/keybindings.conf`.

In the picker: type to filter, `Ctrl-j`/`Ctrl-k` (or `Ctrl-n`/`Ctrl-p`, arrows) to move,
`Enter` to open, `Esc` to cancel, `Ctrl-w`/`Ctrl-u` to delete a word/the line.

## How it works

- **Search.** tms walks each `search_dirs` path (`~/work`, `~/git`, `~/personal`) up to `depth`
  levels and lists every git (or jj) repo it finds. It doesn't descend into a repo. Folders
  that don't exist are skipped.
- **Session names.** The repo's folder name, with `.` replaced by `_`. When two repos share a
  name, both get their parent folders prefixed (`work/api`, `git/api`).
- **Bookmarks** add folders that aren't repos to the picker (`~/.config`, the chezmoi source).
- **Worktrees.** A repo with git worktrees opens with one window per worktree (`main`/`master`
  first). A bare repo with no worktrees gets one created for its HEAD branch.
- **Closing.** `tmux.conf` sets `detach-on-destroy off`, so killing a session moves you to
  another one instead of out of tmux.

## Configuration

`~/.config/tms/config.toml` comes from `dotfiles/dot_config/tms/config.toml.tmpl`. **Edit the
template, not the file.** `tms config`, `tms bookmark` and `tms marks set/delete` write to
the file, and the next `chezmoi apply` overwrites their changes. `tms config list` shows the
effective config with defaults.

| Key | Set to | Meaning |
|---|---|---|
| `default_session` | `Work` | Where `tms kill` lands |
| `session_sort_order` | `LastAttached` | `tms switch` lists the most recent session first |
| `excluded_dirs` | `/node_modules`, `/.cache` | Substrings of a path that stop the search |
| `[[search_dirs]]` | `path`, `depth = 4` | Folders searched for repos |
| `bookmarks` | list of paths | Extra non-repo folders in the picker |
| `[marks]` | `"0" = "<path>"` | Targets for `tms marks <n>` / `Alt-1..4` |
| `[session_configs.<name>]` | `create_script = "<path>"` | Startup script for one session |

Other options: `display_full_path`, `search_submodules`, `list_worktrees` (also list each
worktree in the picker as `repo#branch`), `vcs_providers = ["git", "jj"]`, `[picker_colors]`,
`[shortcuts]` (rebind picker keys, e.g. `"ctrl-k" = "delete_to_line_end"`), `clone_repo_switch`.

## Startup layouts

When tms *creates* a session it types a startup script's path into the first pane, so it runs
there, in the project folder. It uses, in order:

1. `create_script` from `[session_configs.<session name>]` in the config;
2. `<repo>/.tms-create`, if it exists and is executable.

`~/.config/tms/nvim-split` gives the old sessionizer layout: nvim in the top 70%, a shell
below. Use it for every project you like with an entry in `config.toml.tmpl`:

```toml
[session_configs.my_project]
create_script = "{{ .chezmoi.homeDir }}/.config/tms/nvim-split"
```

or from inside a repo, without touching the config:

```bash
ln -s ~/.config/tms/nvim-split .tms-create
echo .tms-create >> .git/info/exclude   # keep it out of git
```

The script runs only when the session is created, not when you switch back to it.

## Other commands

- `tms clone-repo <url> [--path DIR] [--name NAME]`: clone into a search folder and open it.
- `tms init-repo <name>`: create an empty repo in a search folder and open it.
- `tms open-session <name>`: open a session by name, without the picker (scriptable).
- `tms sessions`: list sessions with `*` on the current one, e.g. for `status-right`:
  `set -g status-right "#(tms sessions)"`.
- `tms rename <name>`: rename the session **and move the project folder on disk**.
- `tms start`: create the sessions listed under `[[sessions]]` in the config and attach.
- `tms marks list`: show the marks.

Shell completion is loaded by `zshrc.d/75-tms.zsh` (`source <(COMPLETE=zsh tms)`).
