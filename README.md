# SyberTerminal_Dotfiles

Terminal setup for a remote-ready network / DevOps workstation (Ubuntu, also
works on WSL, Debian, Fedora, Arch and openSUSE), backed up on GitHub and
restored with GNU Stow and one script.

The inspiration is the terminal setup shown by [omerxx](https://github.com/omerxx/dotfiles)
on YouTube, ported to Linux and adjusted for network engineering and DevOps work.

---

## The goal

One GitHub repository holds every configuration file ("dotfile") of every tool.
From it, any new machine (a cloud server, a WSL instance, a rebuilt laptop) can
be set up to the same state with one script: `./install.sh`.

Each tool is added in its own step: install it, add its files to the repo, link
them, commit, push. Every step also updates `install.sh` and this README.

## Set up a new machine

```bash
git clone git@github.com:Syberoot/SyberTerminal_Dotfiles.git ~/SyberTerminal_Dotfiles
cd ~/SyberTerminal_Dotfiles
./install.sh
```

`install.sh` does three things: it installs the programs listed at the top of
the script, it links every package with Stow, and it asks whether zsh should
become the default shell. It detects the package manager (`apt`, `dnf`,
`pacman`, `zypper`) and it is safe to run again at any time.

| Option | Meaning |
|---|---|
| `./install.sh --no-packages` | Only link the dotfiles (programs already installed) |
| `./install.sh --no-chsh` | Do not change the default shell |

---

## File map: where every setting lives

| File | What it does |
|---|---|
| `install.sh` | Installs the programs, links the packages, sets the default shell |
| `zsh/.zshrc` | The entry point. zsh reads it at start; it loads everything in `~/.config/zsh/` |
| `zsh/.zsh_plugins.txt` | The list of zsh plugins (read by antidote, the plugin manager) |
| `zsh/.config/zsh/00-env.zsh` | Environment: PATH, editor, language, XDG folders |
| `zsh/.config/zsh/10-options.zsh` | History, completion behaviour (including hidden folders for `cd`), shell options |
| `zsh/.config/zsh/20-aliases.zsh` | Aliases: `ls`, `ll`, `la`, `lt` (eza), `dot`, `dotst`, `reload` |
| `zsh/.config/zsh/30-keybinds.zsh` | Extra keys: Home, End, Delete, Ctrl-Left/Right |
| `zsh/.config/zsh/40-plugins.zsh` | Plugin settings and loading, the `cd` Tab menu preview, Tab right after `cd`, Up/Down history search |
| `zsh/.config/zsh/tools/fzf.zsh` | fzf keys: Alt-R history, Ctrl-T file, Alt-C folder. Also the final Tab binding |
| `zsh/.config/zsh/tools/starship.zsh` | Starts the starship prompt |
| `starship/.config/starship.toml` | The look of the prompt |

A new tool that only needs a line in the shell gets its own file in
`zsh/.config/zsh/tools/`. A tool with its own configuration gets its own
package folder (like `starship/`).

---

## How this repo works

Each top-level folder is a **package** for one tool. The files inside a package
mirror their location under your home directory:

```
SyberTerminal_Dotfiles/
├── README.md
├── install.sh
├── .gitignore
├── zsh/                          <- package "zsh"
│   ├── .zshrc                    ->  ~/.zshrc
│   ├── .zsh_plugins.txt          ->  ~/.zsh_plugins.txt
│   └── .config/zsh/              ->  ~/.config/zsh/
│       ├── 00-env.zsh ... 40-plugins.zsh
│       └── tools/
│           ├── fzf.zsh
│           └── starship.zsh
└── starship/                     <- package "starship"
    └── .config/starship.toml -> ~/.config/starship.toml
```

**GNU Stow** creates the links. Running `stow zsh` inside the repo makes
`~/.zshrc` a symlink that points to `SyberTerminal_Dotfiles/zsh/.zshrc`.

Why links instead of copies:

- You edit `~/.zshrc` as usual, but you are really editing the file inside the
  repository, so `git status` immediately shows what changed.
- Nothing is duplicated, so the repo and your machine can never drift apart.
- Removing a tool is one command: `stow -D zsh` deletes the links only.

### What `stow zsh` does, step by step

1. Stow looks in the current folder (the repo) for a folder named `zsh`.
   That folder is the package. The name is a folder name here, not the shell.
2. The link target is the parent folder of the repo, which is your home folder.
   You can state it explicitly with `stow -t ~ zsh`.
3. For every file inside `zsh/`, stow creates a link at the same relative
   position under the target: `zsh/.zshrc` becomes `~/.zshrc`,
   `zsh/.config/zsh/10-options.zsh` becomes `~/.config/zsh/10-options.zsh`.
4. Running `stow zsh` again is safe. Existing links are left alone.

See the links yourself:

```bash
ls -l ~/.zshrc ~/.zsh_plugins.txt ~/.config/zsh ~/.config/starship
readlink ~/.zshrc
```

### Adding a tool (the workflow for every step)

1. Install the program (for example `sudo apt install starship`).
2. Create a package folder for it, or add a file to `zsh/.config/zsh/tools/`
   when the tool only needs a line in the shell.
3. Link it: `stow <package>` and check the shell still starts cleanly.
4. Add the program and the package to the two lists in `install.sh`.
5. Commit and push, with one commit per tool.

### Portability rules

- No user names or absolute home paths in any file. Everything uses `$HOME`,
  `$DOTFILES_DIR` or the XDG variables.
- Every tool integration checks that the tool exists before loading it, so a
  partial install never breaks the shell.
- Ubuntu names some programs differently (`bat` is `batcat`, `fd` is `fdfind`).
  The aliases for those steps handle both names.
- Fonts and colours are rendered by the terminal program on your computer
  (Tabby), so the server needs no fonts or desktop.
- `install.sh` detects the package manager and uses the right command for each
  distribution.

---

## Tools and progress

| Status | Tool | Role | Where its files live |
|---|---|---|---|
| done (step 1) | zsh + antidote plugins | shell | `zsh/` |
| done (step 2) | fzf | fuzzy finder, powers the Tab menu and search keys | `zsh/.config/zsh/tools/fzf.zsh` |
| done (step 2) | eza | file listing (`ls` with tree view and column names) | aliases in `20-aliases.zsh` |
| done (step 3) | starship | prompt | `starship/.config/starship.toml` |
| next | tmux + TPM (tmux-sessionx, tmux-floax) | terminal multiplexer | `~/.config/tmux/` |
| planned | lazygit, gh, git-delta | git tools | `~/.config/lazygit/`, `~/.gitconfig` |
| planned | neovim + LazyVim | editor | `~/.config/nvim/` |
| planned | zoxide, atuin | smart `cd`, history search | shell integration + `~/.config/atuin/` |
| planned | bat, fd-find, ripgrep | modern core utilities | aliases + `~/.config/bat/` |
| planned | mise | runtime versions, env vars, tasks | `~/.config/mise/` |
| planned | superfile | file manager | `~/.config/superfile/` |
| planned | workmux | git worktrees + tmux windows for agents | shell completion |
| planned | git settings | name, aliases, delta | `~/.gitconfig` |
| planned | network tools (roadmap step 1) | htop, btop, mtr, tcpdump, traceroute, dig, jq | no config needed |
| optional | tabby | terminal emulator on your computer | `~/.config/tabby/config.yaml` |

A Nerd Font is needed in the terminal program on your computer (Tabby), not on
the server.

---

## Step 1 - zsh

Plugins, loaded in this order (see `zsh/.zsh_plugins.txt`):

| Plugin | What it does |
|---|---|
| Aloxaf/fzf-tab | Tab completion becomes a fuzzy-searchable list |
| zsh-users/zsh-autosuggestions | Grey suggestion from your history, accept with Right arrow |
| jeffreytse/zsh-vi-mode | Vim keys on the command line: `Esc` for normal mode, `i` to insert |
| zdharma-continuum/fast-syntax-highlighting | Command colours while you type |
| zsh-users/zsh-history-substring-search | Type part of a command, then Up/Down walk through matches |

Plugin manager: [antidote](https://antidote.sh). It is downloaded automatically on
the first shell start; the plugin list is `~/.zsh_plugins.txt`.

Useful keys and commands:

| Keys / command | Action |
|---|---|
| `Esc`, then `h j k l`, `w`, `b`, `0`, `$` | Move like in Vim |
| `Esc` `ciw`, `Esc` `dw`, `Esc` `yy` | Edit like in Vim |
| `i`, `a`, `I`, `A` | Back to insert mode |
| Up / Down | History search for what you already typed |
| Right arrow | Accept the grey suggestion |
| Tab | Fuzzy completion list |
| `antidote update` | Update all plugins |
| `reload` | Restart the shell after editing config |
| `dot` | Go to this repository |

---

## Step 2 - fzf and eza

```bash
sudo apt install -y fzf eza
```

What you get:

- **`ls` shows a tree.** Two levels deep, hidden files included, with the
  permission, owner, size and date columns and a header row naming each column.
  `ll` is one level with columns, `la` one level without columns, `lt` shows
  only folders, three levels deep. To go back to the plain `ls`, run `command ls`.
- **Tab opens a menu.** Type `cd` and press Tab (with or without a space): a
  list of folders opens, hidden folders included, with a preview of the
  highlighted folder on the right. `Tab` moves down, `Shift-Tab` moves up,
  `Enter` chooses, `Esc` closes, typing filters the list.
- **Search keys from fzf:** `Alt-R` searches your command history (not Ctrl-R,
  because Tabby uses Ctrl-R to reconnect), `Ctrl-T` inserts a file name,
  `Alt-C` changes into a folder.

Where to change things:

| To change | Edit |
|---|---|
| The columns or depth of `ls` | the aliases in `zsh/.config/zsh/20-aliases.zsh` |
| The folder preview of the Tab menu | the `fzf-preview` line in `40-plugins.zsh` |
| The history search key | the two `bindkey` lines with `\er` in `tools/fzf.zsh` |
| Whether `cd` lists hidden folders | the `_cd_with_hidden` block in `10-options.zsh` |

---

## Step 3 - starship (the prompt)

```bash
sudo apt install -y starship
```

The prompt is configured by `starship/.config/starship.toml`. If you
have your own preset, replace that file with it, then:

```bash
cd ~/SyberTerminal_Dotfiles
stow starship
exec zsh
```

The default file in this repo shows `user@hostname`, the current folder (up to
four levels), the git branch and status, the duration of commands that took
longer than two seconds, and a green arrow that turns red when the last
command failed. All options: [starship.rs/config](https://starship.rs/config/).
Run `starship config` to see the configuration starship actually loaded.
