# =============================================================================
#  SyberTerminal dotfiles - zsh entry point
#  Package: zsh/
#
#  This file is a symlink created by GNU Stow. The real file lives in
#  $DOTFILES_DIR/zsh/.zshrc  - edit it there, then commit + push.
#
#  Everything else lives in ~/.config/zsh/ and is loaded in this order:
#    00-env.zsh        environment variables (PATH, editor, XDG dirs)
#    10-options.zsh    history, completion, shell options
#    20-aliases.zsh    aliases
#    30-keybinds.zsh   extra key bindings
#    40-plugins.zsh    plugin manager (antidote) + plugin settings
#    tools/*.zsh       one file per CLI tool that needs shell integration
#                      (starship, fzf, zoxide, atuin, mise, ... added per step)
# =============================================================================

ZSH_CONFIG_DIR="$HOME/.config/zsh"

# Load the numbered modules in order, then every tool integration.
# (N) means "no error when the pattern matches nothing".
for _zsh_module in "$ZSH_CONFIG_DIR"/[0-9][0-9]-*.zsh(N) "$ZSH_CONFIG_DIR"/tools/*.zsh(N); do
  [[ -r "$_zsh_module" ]] && source "$_zsh_module"
done
unset _zsh_module
