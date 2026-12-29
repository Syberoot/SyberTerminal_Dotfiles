# Aliases.
# Tool-specific aliases (eza, bat, ...) are added here in their own step.

# --- Listing (replaced by eza aliases in the eza step) ----------------------
alias ls='ls --color=auto'
alias ll='ls -lah'
alias la='ls -A'

# --- Dotfiles workflow -------------------------------------------------------
alias dot='cd "$DOTFILES_DIR"'          # go to the dotfiles repo
alias dotst='git -C "$DOTFILES_DIR" status -s'
alias reload='exec zsh'                 # restart the shell after editing config
