# Extra key bindings. The vi keys are handled by the zsh-vi-mode plugin.
#
# To find the code for any key, run `cat -v` and press the key.
# These bindings apply to insert mode (and the emacs keymap).

# Home / End / Delete
bindkey '^[[H' beginning-of-line
bindkey '^[[F' end-of-line
bindkey '^[[3~' delete-char

# Ctrl + Left / Right: jump between words
bindkey '^[[1;5D' backward-word
bindkey '^[[1;5C' forward-word
