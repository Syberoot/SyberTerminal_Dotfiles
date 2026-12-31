# starship: the prompt (installed in step 3).
# Its settings are in ~/.config/starship.toml.
# Run `starship config` to see the final configuration.
if (( $+commands[starship] )); then
  eval "$(starship init zsh)"
fi
