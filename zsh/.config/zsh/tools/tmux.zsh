# tmux: the terminal multiplexer (installed in step 4).
# Its settings are in ~/.config/tmux/tmux.conf (package tmux/).
# Plugins are installed by TPM into ~/.tmux/plugins (not part of the repo).
if (( $+commands[tmux] )); then
  # One command to start or resume: attach to the session "main", or create it.
  alias tm='tmux new -A -s main'
  alias tl='tmux ls'

  # Optional: attach automatically when you log in over SSH, so a lost
  # connection never loses your work. Remove the # on the next line to enable.
  # if [[ -n "$SSH_CONNECTION" && -z "$TMUX" && -t 1 ]]; then exec tmux new -A -s main; fi
fi
