# tmux: the terminal multiplexer (installed in step 4).
# Its settings are in ~/.config/tmux/tmux.conf (package tmux/).
# Plugins are installed by TPM into ~/.local/share/tmux/plugins (not in the repo).
if (( $+commands[tmux] )); then
  alias tl='tmux ls'
  # In a shell started with NO_TMUX=1, this still opens the session "main".
  alias tm='tmux new -A -D -s main'

  # Start tmux automatically on every login, so a lost connection never loses
  # your work. The session "main" is reused if it already exists.
  # This does not start:
  #   - inside tmux ($TMUX is set there),
  #   - when NO_TMUX is set:        NO_TMUX=1 ssh server   -> a plain shell,
  #   - in terminals without a keyboard attached (scp, rsync, scripts),
  #   - inside VS Code's integrated terminal.
  if [[ -z "$TMUX" && -z "$NO_TMUX" && -t 1 && -z "$VSCODE_SHELL_INTEGRATION" ]]; then
    # -A: attach to "main" if it exists, otherwise create it.
    # -D: detach a previous connection to "main" (after a lost connection).
    exec tmux new -A -D -s main
  fi
fi
