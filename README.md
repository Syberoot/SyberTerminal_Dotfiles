# SyberTerminal_Dotfiles

Terminal setup for a remote-ready network / DevOps workstation (Ubuntu),
backed up on GitHub and restored with GNU Stow.

The inspiration is the terminal setup shown by [omerxx](https://github.com/omerxx/dotfiles)
on YouTube, ported to Linux and adjusted for network engineering and DevOps work.

---

## How this repo works

Each top-level folder is a **package** for one tool. The files inside a package
mirror their location under your home directory:

```
SyberTerminal_Dotfiles/
├── README.md
├── .gitignore
└── zsh/                          <- package "zsh"
    ├── .zshrc                    ->  ~/.zshrc
    ├── .zsh_plugins.txt          ->  ~/.zsh_plugins.txt
    └── .config/zsh/              ->  ~/.config/zsh/
        ├── 00-env.zsh
        ├── 10-options.zsh
        ├── 20-aliases.zsh
        ├── 30-keybinds.zsh
        ├── 40-plugins.zsh
        └── tools/                <- one shell-integration file per CLI tool
```

**GNU Stow** creates the links. Running `stow zsh` inside the repo makes
`~/.zshrc` a symlink that points to `SyberTerminal_Dotfiles/zsh/.zshrc`.

Why links instead of copies:

- You edit `~/.zshrc` as usual, but you are really editing the file inside the
  repository, so `git status` immediately shows what changed.
- Nothing is duplicated, so the repo and your machine can never drift apart.
- Removing a tool is one command: `stow -D zsh` deletes the links only.

### Adding a tool (the workflow for every step)

1. Install the program (for example `sudo apt install fzf`).
2. Create a package folder for it, or add a file to `zsh/.config/zsh/tools/`
   when the tool only needs a line in the shell.
3. Link it: `stow <package>` and check the shell still starts cleanly.
4. Commit and push, with one commit per tool.

---

## Tools and progress

| Status | Tool | Role | Where its files live |
|---|---|---|---|
| done | zsh + antidote plugins | shell | `zsh/` |
| planned | starship | prompt | `~/.config/starship/starship.toml` |
| planned | tmux + TPM (tmux-sessionx, tmux-floax) | terminal multiplexer | `~/.config/tmux/` |
| planned | neovim + LazyVim | editor | `~/.config/nvim/` |
| planned | superfile | file manager | `~/.config/superfile/` |
| planned | mise | runtime versions, env vars, tasks | `~/.config/mise/` |
| planned | fzf, zoxide, atuin | search and navigation | shell integration + `~/.config/atuin/` |
| planned | eza, bat, fd-find, ripgrep | modern core utilities | shell aliases + `~/.config/bat/` |
| planned | workmux | git worktrees + tmux windows for agents | shell completion |
| planned | tabby | terminal emulator (desktop app) | `~/.config/tabby/config.yaml` |
| planned | git, ssh | identity and connection settings | `~/.gitconfig`, `~/.ssh/config` |

A Nerd Font is required once starship, eza, superfile or LazyVim are installed.

---

## Step 1 - zsh (done)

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

Install on a new machine:

```bash
sudo apt update && sudo apt install -y zsh git stow
chsh -s "$(command -v zsh)"        # make zsh the default login shell

cd ~/SyberTerminal_Dotfiles
stow zsh                           # link ~/.zshrc and ~/.config/zsh
exec zsh                           # first start downloads antidote + plugins
```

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
