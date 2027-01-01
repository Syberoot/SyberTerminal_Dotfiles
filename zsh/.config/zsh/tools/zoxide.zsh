# zoxide: a smarter `cd` that remembers the folders you visit (installed in step 7).
#   z name      jump to the folder that matches best
#   zi          pick a folder from a list (uses fzf)
if (( $+commands[zoxide] )); then
  eval "$(zoxide init zsh)"
fi
