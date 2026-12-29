# Environment variables for interactive shells.
#
# NOTE: .zshrc is only read by *interactive* shells. Scripts, cron jobs and
# non-interactive SSH commands do not see these variables.

# --- XDG directories (where most modern tools keep their files) -------------
export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
export XDG_CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"
export XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"

# --- Location of this dotfiles repo (used by aliases in 20-aliases.zsh) -----
export DOTFILES_DIR="${DOTFILES_DIR:-$HOME/SyberTerminal_Dotfiles}"

# --- PATH --------------------------------------------------------------------
# User-installed tools (starship, mise, atuin, ...) install into ~/.local/bin.
# `typeset -U` keeps the array free of duplicates.
typeset -U path PATH
path=("$HOME/.local/bin" "$HOME/.cargo/bin" $path)
export PATH

# --- Editor ------------------------------------------------------------------
# Use neovim as soon as it is installed (nvim step), otherwise fall back.
if (( $+commands[nvim] )); then
  export EDITOR=nvim VISUAL=nvim
elif (( $+commands[vim] )); then
  export EDITOR=vim VISUAL=vim
else
  export EDITOR=nano VISUAL=nano
fi

# --- Locale ------------------------------------------------------------------
# A minimal install may have no locale set. C.UTF-8 always exists and is safe.
export LANG="${LANG:-C.UTF-8}"
