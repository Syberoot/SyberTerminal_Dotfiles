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
| `install.sh` | Installs the programs, links the packages, downloads the tmux plugins, creates the private git settings, renames files that block linking (keeping a `.old` copy), sets the default shell |
| `zsh/.zshrc` | The entry point. zsh reads it at start; it loads everything in `~/.config/zsh/` |
| `zsh/.zsh_plugins.txt` | The list of zsh plugins (read by antidote, the plugin manager) |
| `zsh/.config/zsh/00-env.zsh` | Environment: PATH, editor, language, XDG folders |
| `zsh/.config/zsh/10-options.zsh` | History, completion behaviour (including hidden folders for `cd`), shell options |
| `zsh/.config/zsh/20-aliases.zsh` | Aliases: `ls`, `ll`, `la`, `lt` (eza), `dot`, `dotst`, `reload` |
| `zsh/.config/zsh/30-keybinds.zsh` | Extra keys: Home, End, Delete, Ctrl-Left/Right |
| `zsh/.config/zsh/40-plugins.zsh` | Plugin settings and loading, the `cd` Tab menu preview, Tab right after `cd`, Up/Down history search |
| `zsh/.config/zsh/tools/fzf.zsh` | fzf keys: Alt-R history, Ctrl-T file, Alt-C folder. Also the final Tab binding |
| `zsh/.config/zsh/tools/zoxide.zsh` | Loads zoxide (`z`, `zi`) |
| `zsh/.config/zsh/tools/atuin.zsh` | Loads atuin (history database) |
| `atuin/.config/atuin/config.toml` | atuin settings |
| `bat/.config/bat/config` | bat settings (the coloured `cat`) |
| `zsh/.config/zsh/tools/mise.zsh` | Puts the tools installed by mise on the PATH |
| `mise/.config/mise/config.toml` | Which tool versions mise installs (Node.js, superfile) |
| `superfile/.config/superfile/config.toml` | superfile settings |
| `zsh/.config/zsh/tools/starship.zsh` | Starts the starship prompt |
| `tmux/.config/tmux/tmux.conf` | tmux: keys, status line, plugins (sessionx, floax, resurrect, continuum) |
| `zsh/.config/zsh/tools/tmux.zsh` | Starts tmux automatically on every login, shortcuts `tm` and `tl` |
| `zsh/.config/zsh/tools/git.zsh` | Turns on git-delta when it is installed, shortcut `lg` for lazygit |
| `zsh/.config/zsh/tools/nvim.zsh` | Makes `v` and `vim` open Neovim |
| `nvim/.config/nvim/` | Neovim with LazyVim: `init.lua`, `lua/config/*.lua`, your plugins in `lua/plugins/`, `lazy-lock.json` pins the plugin versions |
| `git/.gitconfig` | git settings and shortcuts. Links to `~/.gitconfig`. Your name and email stay in `~/.gitconfig.local`, which is never in the repo |
| `git/.config/git/ignore` | Files git ignores in every repository |
| `lazygit/.config/lazygit/config.yml` | lazygit settings |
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
│           ├── starship.zsh
│           ├── tmux.zsh
│           └── git.zsh
├── starship/                     <- package "starship"
│   └── .config/starship.toml -> ~/.config/starship.toml
├── tmux/                         <- package "tmux"
│   └── .config/tmux/tmux.conf -> ~/.config/tmux/tmux.conf
├── git/                          <- package "git"
│   ├── .gitconfig             -> ~/.gitconfig
│   └── .config/git/ignore     -> ~/.config/git/ignore
└── lazygit/                      <- package "lazygit"
    └── .config/lazygit/config.yml -> ~/.config/lazygit/config.yml
```

Cheat sheets for every step: [Syberoot/CheatSheets](https://github.com/Syberoot/CheatSheets)

Not in the repository (downloaded again on each machine): the zsh plugins in
`~/.cache/antidote` and the tmux plugins in `~/.local/share/tmux/plugins`.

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
| done (step 4) | tmux + TPM (tmux-sessionx, tmux-floax, resurrect, continuum) | terminal multiplexer | `tmux/.config/tmux/tmux.conf` |
| done (step 5) | git, lazygit, gh, git-delta | git settings, menu-driven git, GitHub CLI, coloured diffs | `git/`, `lazygit/` |
| done (step 6) | neovim + LazyVim, ripgrep, fd-find, gcc | editor | `nvim/.config/nvim/` |
| done (step 7) | zoxide, atuin, bat | smart `cd`, history search, coloured `cat` | `atuin/`, `bat/`, files in `tools/` |
| done (step 8) | superfile, mise (Node.js) | file manager; tool versions | `superfile/`, `mise/` |
| planned | workmux | git worktrees + tmux windows for agents | shell completion |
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

The prompt is configured by `starship/.config/starship.toml`. This file is
now your own preset, so nothing needs to be replaced by hand any more.

```bash
cd ~/SyberTerminal_Dotfiles
stow starship
exec zsh
```

The preset shows, on one line: the system icon, the user name, the current
folder, the git branch and its status, the versions of the languages used in
the folder (Python, Go, Terraform, Docker, ...), the server name when
connected over SSH, the duration of slow commands, memory use and the time.
The second line is the prompt `❯`, which turns red when the last command
failed. All options: [starship.rs/config](https://starship.rs/config/).

---

## Step 4 - tmux (sessions that survive a lost connection)

```bash
sudo apt install -y tmux
./install.sh --no-packages        # links the package and downloads the tmux plugins
exec zsh
```

**What tmux is.** A *multiplexer*: one program that keeps several terminals
(sessions, windows, panes) open inside itself. tmux keeps running on the server
when your SSH connection drops. You log in again, attach, and everything is
still there, still running. That is why it is the main tool for remote work.

**TPM** is the tmux plugin manager (like antidote for zsh). It downloads the
plugins listed in `tmux.conf` into `~/.local/share/tmux/plugins`. Inside tmux,
`prefix + I` installs them and `prefix + U` updates them.

| Plugin | Opened with | What it does |
|---|---|---|
| tmux-sessionx | `prefix + o` | Lists your sessions in a fuzzy-searchable window with a preview. Type to search, Enter to open. Type a new name and press Enter to create a session. Ctrl-n and Ctrl-p move in the list, Ctrl-w lists windows, Esc closes |
| tmux-floax | `prefix + p` | A floating pane over the current window for a quick command. It stays alive when closed, so you return to the same shell. `prefix + P` opens its menu |
| tmux-resurrect | `prefix + Ctrl-s` / `Ctrl-r` | Saves all sessions, windows and panes to disk, or restores them |
| tmux-continuum | automatic | Saves every 15 minutes and restores after a reboot or when tmux starts |

**The prefix.** tmux waits for a prefix key before every command. Here it is
`Ctrl-b`: press Ctrl-b, release it, then press the next key.

| Keys | Action |
|---|---|
| `prefix + \|` | Split: new pane on the right |
| `prefix + -` | Split: new pane below |
| `prefix + h j k l` | Move to the pane left, down, up, right |
| `prefix + H J K L` (repeat) | Make the pane bigger or smaller |
| `prefix + c` | New window, in the same folder |
| `prefix + Left` / `prefix + Right` | Previous / next window |
| `prefix + z` | Zoom: one pane fills the window, again to go back |
| `prefix + [` then `v`, `y` | Scroll and copy: `v` starts selecting, `y` copies to the clipboard of your computer |
| `prefix + d` | Detach: leave tmux, everything keeps running |
| `tm` | In a shell without tmux: open the session `main` |
| `prefix + [` then `PageUp` | Scroll back through the history. `q` returns |
| `prefix + r` | Reload the configuration after editing it |
| `prefix + x` | Close a pane (tmux asks for confirmation) |

The mouse is on in tmux: the wheel scrolls back through the history, a click
selects a pane, and dragging selects text. A right-click pastes the last
selection. Tabby's own context menu opens with Shift and right-click
(together). To give the mouse back to Tabby completely, change `mouse on` to
`mouse off` in `tmux.conf`; the wheel then sends Up and Down keys to the shell
instead of scrolling.

**tmux starts automatically.** Every login lands directly in the session
`main`, also after a reboot or a lost connection. To get a shell without tmux,
log in with `NO_TMUX=1` set (`NO_TMUX=1 ssh server`) or run `NO_TMUX=1 zsh`.
The setting is in `zsh/.config/zsh/tools/tmux.zsh`.

Where to change things:

| To change | Edit in `tmux/.config/tmux/tmux.conf` |
|---|---|
| The prefix key | the two lines after "Prefix key" |
| Keys for splits and panes | the "Key bindings" block |
| The status line | the "Status line" block |
| Which plugins load, and their keys | the "Plugins" block |

---

## Step 5 - git, lazygit, gh and git-delta

```bash
sudo apt install -y lazygit gh git-delta
./install.sh --no-packages --no-chsh   # links the packages and creates ~/.gitconfig.local
exec zsh
```

Then open `~/.gitconfig.local` once and fill in your name and email. Until you
do, git refuses to commit, so no commit gets a wrong author.

| Tool | What it is | How you use it |
|---|---|---|
| git settings | `git/.gitconfig` (public) and `~/.gitconfig.local` (private) | Shortcuts like `git st`, safer `git pull`, Linux line endings |
| lazygit | Menu-driven git for the terminal | Type `lg` inside a repository. `?` shows every key |
| gh | The GitHub command-line tool | `gh auth login` once, then `gh pr create`, `gh issue list`, ... |
| git-delta | Coloured diffs with line numbers | Automatic in `git log`, `git show`, `git diff` |

The dotfiles workflow from now on:

```bash
dot            # go to the repository (alias)
git st         # what changed
git add -A     # stage everything
git cm "msg"   # commit
git push       # upload (creates the branch on GitHub if it is new)
```

---

## Step 6 - Neovim with LazyVim

```bash
sudo apt install -y neovim ripgrep fd-find gcc
./install.sh --no-packages --no-chsh   # links the package and links fd to fdfind
```

**Neovim** is the editor (a modern Vim). **LazyVim** is a configuration for it
that turns it into an editor with completion, syntax colours, file search, git
integration and a file tree, without setting all of that up yourself.
**lazy.nvim** is the plugin manager inside Neovim; it downloads the plugins
into `~/.local/share/nvim`.

The first start downloads the plugins and compiles the syntax parsers; that
takes a minute. Open a file with `nvim file`, or `v file`, or `vim file`.

| Do this | How |
|---|---|
| Find a file by name | `Space Space`, type part of the name, `Enter` |
| Search for text in all files | `Space /` |
| Open the file tree | `Space e` |
| Open lazygit | `Space g g` |
| Save | `Ctrl-s` (or `:w`) |
| Quit | `:q` (or `Space q q` for all) |
| Install or update plugins | `:Lazy` |
| Add language support (Python, YAML, ...) | `:LazyExtras`, move with `j` `k`, choose with `x` |
| Update LazyVim itself | `:Lazy sync` |
| Check that everything works | `:checkhealth` |

The full key list is in the [Neovim cheat sheet](https://github.com/Syberoot/CheatSheets).

| File | Purpose |
|---|---|
| `nvim/.config/nvim/init.lua` | Entry point. Loads `lua/config/` and `lua/plugins/` |
| `nvim/.config/nvim/lua/config/options.lua` | Your editor settings |
| `nvim/.config/nvim/lua/config/keymaps.lua` | Your own keys |
| `nvim/.config/nvim/lua/plugins/syberterminal.lua` | Your own plugins |
| `nvim/.config/nvim/lazy-lock.json` | The exact plugin versions in use. Keep it, so every machine gets the same setup |
| `nvim/.config/nvim/lazyvim.json` | The LazyVim extras that are switched on |

The colours come from the default theme (tokyonight). A theme can be changed
in `lua/plugins/` later.

---

## Step 7 - zoxide, atuin and bat

```bash
sudo apt install -y zoxide atuin bat
./install.sh --no-packages --no-chsh   # links the packages and links bat -> batcat
```

| Tool | What it does | How you use it |
|---|---|---|
| zoxide | Remembers the folders you visit | `z dot` jumps to the best match, `zi` shows a list. Also used by the tmux session switcher (`prefix + o`) |
| atuin | Keeps every command in a database and searches it | `Alt-r` opens the search. Up and Down keep their quick in-line search |
| bat | `cat` with colours | `cat file` prints with colours, `bat file` adds line numbers and a pager, `ccat` is the plain `cat` |

Ubuntu calls the programs `batcat` and `fdfind`. `install.sh` links them in
`~/.local/bin` as `bat` and `fd`.

| Settings | File |
|---|---|
| atuin | `atuin/.config/atuin/config.toml` |
| bat | `bat/.config/bat/config` |
| History search key | `zsh/.config/zsh/tools/fzf.zsh` (the lines with `\er`) |

---

## Step 8 - superfile and mise

```bash
./install.sh --no-chsh     # installs mise with its official installer, links the packages,
                           # then run once:  mise install
```

| Tool | What it is | How you use it |
|---|---|---|
| superfile | A file manager for the terminal with a preview | `spf`. Press `?` inside for every key |
| mise | Installs and manages versions of development tools | `mise install` installs what `mise/.config/mise/config.toml` lists |

The mise config lists Node.js (needed by some language servers in Neovim) and
superfile itself. To add a tool: `mise use -g name@version`. It is then
written into the config file and installed on every machine.

More tools come with the later roadmap steps, for example Python in step 2:
`mise use -g python@3.12`. Building Python needs
`sudo apt install build-essential libssl-dev zlib1g-dev libbz2-dev libreadline-dev libsqlite3-dev libffi-dev liblzma-dev`.
