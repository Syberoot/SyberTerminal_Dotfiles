# Neovim with LazyVim (installed in step 6).
# Its settings are in ~/.config/nvim (package nvim/). Plugins are downloaded by
# lazy.nvim into ~/.local/share/nvim (not in the repo).
if (( $+commands[nvim] )); then
  alias v='nvim'
  alias vim='nvim'          # make "vim" open Neovim instead of the old Vim
fi
