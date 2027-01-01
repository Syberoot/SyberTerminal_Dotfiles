#!/usr/bin/env bash
# =============================================================================
#  SyberTerminal_Dotfiles - installer
#
#  Sets up a new Linux machine (Ubuntu, Debian, Fedora, Arch, openSUSE, WSL):
#    1. installs the programs the dotfiles need,
#    2. links every package in this repository into your home folder (stow),
#    3. downloads the tmux plugins (TPM),
#    4. prepares your private git settings (~/.gitconfig.local),
#    5. links the commands with other names on Ubuntu (fd, ...),
#    6. optionally makes zsh your default shell.
#
#  Usage:
#    ./install.sh                 do everything
#    ./install.sh --no-packages   only link the dotfiles (programs already installed)
#    ./install.sh --no-chsh       do not change the default shell
#
#  The script is safe to run again at any time: already installed programs and
#  existing links are left alone.
#
#  When you add a tool to the dotfiles, update the two lists below.
# =============================================================================
set -euo pipefail

# --- Options -------------------------------------------------------------------
NO_PACKAGES=0
NO_CHSH=0
for arg in "$@"; do
  case "$arg" in
    --no-packages) NO_PACKAGES=1 ;;
    --no-chsh)     NO_CHSH=1 ;;
    -h|--help)     sed -n '2,17p' "$0"; exit 0 ;;
    *)             printf 'unknown option: %s\n' "$arg" >&2; exit 1 ;;
  esac
done

# --- Programs this repository needs -------------------------------------------
# "command:package" pairs. The command is checked; the package is installed
# when the command is missing. Names are the same on apt, dnf and pacman
# unless a second entry with the same command gives another name.
PROGRAMS=(
  "git:git"
  "stow:stow"
  "zsh:zsh"
  "curl:curl"
  "fzf:fzf"
  "eza:eza"
  "starship:starship"       # step 3
  "tmux:tmux"               # step 4
  "lazygit:lazygit"         # step 5
  "gh:gh"                   # step 5 (GitHub CLI)
  "delta:git-delta"         # step 5 (package name is "delta" on Arch: see pkg_name)
  "nvim:neovim"             # step 6 (needs 0.11.2 or newer)
  "rg:ripgrep"              # step 6: search in files (used by LazyVim)
  "fdfind:fd-find"          # step 6: find files (called "fd" everywhere except Ubuntu/Debian)
  "cc:gcc"                  # step 6: a C compiler is needed by nvim-treesitter
)

# --- Packages (top-level folders in this repo) to link ----------------------
PACKAGES=(
  "zsh"                     # steps 1-2
  "starship"                # step 3
  "tmux"                    # step 4
  "git"                     # step 5: ~/.gitconfig and ~/.config/git/ignore
  "lazygit"                 # step 5
  "nvim"                    # step 6: ~/.config/nvim (LazyVim)
)

# --- Helpers ------------------------------------------------------------------
log()  { printf '\033[1;32m[install]\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[install]\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31m[install]\033[0m %s\n' "$*" >&2; exit 1; }

REPO_DIR="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
[ -d "$REPO_DIR/zsh" ] || die "run this script from inside the SyberTerminal_Dotfiles folder"

SUDO=""
if [ "$(id -u)" -ne 0 ] && command -v sudo >/dev/null; then
  SUDO="sudo"
fi

# Detect the package manager from /etc/os-release
PKG=""
if [ -r /etc/os-release ]; then
  # shellcheck disable=SC1091
  . /etc/os-release
  case "${ID:-}:${ID_LIKE:-}" in
    *debian*|*ubuntu*) PKG="apt" ;;
    *fedora*|*rhel*|*centos*) PKG="dnf" ;;
    *arch*|*manjaro*) PKG="pacman" ;;
    *suse*) PKG="zypper" ;;
  esac
fi

pkg_name() {              # a few packages have another name on one distribution
  case "$1:$PKG" in
    git-delta:pacman) echo delta ;;
    *)               echo "$1" ;;
  esac
}

pkg_install() {           # pkg_install <package>
  case "$PKG" in
    apt)     $SUDO apt-get update -qq && $SUDO apt-get install -y "$1" ;;
    dnf)     $SUDO dnf install -y "$1" ;;
    pacman)  $SUDO pacman -S --needed --noconfirm "$1" ;;
    zypper)  $SUDO zypper --non-interactive install "$1" ;;
    *)       return 1 ;;
  esac
}

# --- 1. Programs ---------------------------------------------------------------
if [ "${NO_PACKAGES:-0}" = 1 ]; then
  log "skipping program installation (--no-packages)"
else
  case "$PKG" in
    apt)    log "package manager: apt (${PRETTY_NAME:-Debian/Ubuntu})" ;;
    dnf)    log "package manager: dnf (${PRETTY_NAME:-Fedora/RHEL})" ;;
    pacman) log "package manager: pacman (${PRETTY_NAME:-Arch})" ;;
    zypper) log "package manager: zypper (${PRETTY_NAME:-openSUSE})" ;;
    *)      warn "unknown distribution: install these programs yourself: ${PROGRAMS[*]%%:*}" ;;
  esac
  for entry in "${PROGRAMS[@]}"; do
    cmd="${entry%%:*}"
    pkg="${entry#*:}"
    if command -v "$cmd" >/dev/null 2>&1; then
      log "have     $cmd"
      continue
    fi
    if pkg_install "$(pkg_name "$pkg")"; then
      log "installed $pkg"
    else
      warn "could not install $pkg - install it by hand before using $cmd"
    fi
  done
fi

# --- 2. Link the dotfiles with stow --------------------------------------------
command -v stow >/dev/null 2>&1 || die "GNU stow is not installed (apt install stow)"
log "linking packages into $HOME: ${PACKAGES[*]}"
if ! stow -d "$REPO_DIR" -t "$HOME" "${PACKAGES[@]}"; then
  die "stow found a conflict. Move the file it names out of the way (for example
       mv ~/.zshrc ~/.zshrc.backup) and run the script again."
fi
log "linked. Check with: ls -l ~/.zshrc"

# --- 3. tmux plugins (TPM) ------------------------------------------------------
# TPM is cloned once into ~/.local/share/tmux/plugins; its installer then
# downloads the plugins listed in ~/.config/tmux/tmux.conf, so tmux is
# complete on its first start.
TPM_DIR="$HOME/.local/share/tmux/plugins/tpm"
if command -v tmux >/dev/null 2>&1 && [ -f "$HOME/.config/tmux/tmux.conf" ]; then
  if [ ! -d "$TPM_DIR" ]; then
    log "downloading the tmux plugin manager (TPM)"
    git clone -q https://github.com/tmux-plugins/tpm "$TPM_DIR" || warn "could not download TPM"
  fi
  if [ -x "$TPM_DIR/bin/install_plugins" ]; then
    log "installing the tmux plugins"
    "$TPM_DIR/bin/install_plugins" >/dev/null || warn "tmux plugins not installed: open tmux and press prefix + I"
  fi
fi

# --- 4. Private git settings ---------------------------------------------------
# Name and email belong in ~/.gitconfig.local, not in the public repository.
if [ ! -f "$HOME/.gitconfig.local" ]; then
  cat > "$HOME/.gitconfig.local" <<'LOCAL'
# Private git settings for this machine. Fill in your name and email, then
# remove the # at the start of the three lines. Until then, git refuses to
# commit, which is safer than committing with a wrong name.
# [user]
#     name = Your Name
#     email = you@example.com
LOCAL
  log "created ~/.gitconfig.local - fill in your name and email"
fi

# --- 5. Ubuntu names some commands differently ---------------------------------
# Ubuntu and Debian install the file finder as "fdfind". LazyVim and most
# tools look for "fd". A link in ~/.local/bin fixes this without renaming
# the system file. (The same is done for "batcat" in the bat step.)
if command -v fdfind >/dev/null 2>&1 && ! command -v fd >/dev/null 2>&1; then
  mkdir -p "$HOME/.local/bin"
  ln -sf "$(command -v fdfind)" "$HOME/.local/bin/fd"
  log "linked fd -> fdfind in ~/.local/bin"
fi

# --- 6. Default shell ----------------------------------------------------------
ZSH_BIN="$(command -v zsh || true)"
if [ -z "$ZSH_BIN" ]; then
  warn "zsh is not installed yet"
elif [ "${NO_CHSH:-0}" = 1 ]; then
  log "default shell left unchanged (--no-chsh)"
elif [ "$SHELL" = "$ZSH_BIN" ]; then
  log "zsh is already your default shell"
else
  printf 'Make zsh your default shell? [y/N] '
  read -r answer
  if [ "$answer" = "y" ] || [ "$answer" = "Y" ]; then
    chsh -s "$ZSH_BIN"
    log "default shell changed to zsh (takes effect at the next login)"
  fi
fi

log "done. Start the shell with:  exec zsh"
