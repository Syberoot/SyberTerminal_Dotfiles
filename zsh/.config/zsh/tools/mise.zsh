# mise: manages the versions of development tools such as Node.js (installed in step 8).
# The tools and versions are listed in ~/.config/mise/config.toml (package mise/).
if (( $+commands[mise] )); then
  eval "$(mise activate zsh)"
fi
