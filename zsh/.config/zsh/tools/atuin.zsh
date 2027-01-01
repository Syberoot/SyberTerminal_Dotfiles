# atuin: your command history in a searchable database (installed in step 7).
# Settings: ~/.config/atuin/config.toml (package atuin/).
# atuin's own Up key is switched off, so Up/Down keep the quick in-line search
# (history-substring-search). The full search opens on Alt-r; that key is set
# in fzf.zsh, which loads after this file.
if (( $+commands[atuin] )); then
  eval "$(atuin init zsh --disable-up-arrow --disable-ctrl-r)"
fi
