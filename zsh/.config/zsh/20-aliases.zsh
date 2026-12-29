# Aliases.
# Tool-specific aliases are added here in the step that installs the tool.

# --- File listing: eza (modern replacement for ls) ---------------------------
# Installed in step 2. If eza is missing (a machine where install.sh has not
# run yet), the plain ls aliases are used instead, so the shell always starts.
if (( $+commands[eza] )); then
  # Default: tree, 2 levels deep, hidden files included, with the permission,
  # owner, size and date columns. Icons need a Nerd Font in the terminal
  # program on your computer (Tabby), not on the server.
  # Add --ignore-glob='.git' to hide the .git folder contents.
  alias ls='eza --all --long --tree --level=2 --icons --git --group-directories-first'
  alias ll='eza --all --long --icons --git --group-directories-first'  # one level
  alias la='eza --all --icons --group-directories-first'               # one level, no columns
  alias lt='eza --tree --level=3 --only-dirs --icons'                  # folders only, 3 levels
else
  alias ls='ls --color=auto'
  alias ll='ls -lah'
  alias la='ls -A'
fi

# --- Dotfiles workflow -------------------------------------------------------
alias dot='cd "$DOTFILES_DIR"'          # go to the dotfiles repo
alias dotst='git -C "$DOTFILES_DIR" status -s'
alias reload='exec zsh'                 # restart the shell after editing config
