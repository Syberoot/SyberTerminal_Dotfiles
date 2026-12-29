# fzf: the fuzzy finder (installed in step 2).
# It powers the Tab menu (fzf-tab plugin) and adds three key bindings:
#   Ctrl-R   search your command history
#   Ctrl-T   insert a file name found by fuzzy search
#   Alt-C    change into a folder found by fuzzy search
if (( $+commands[fzf] )); then
  source <(fzf --zsh)
fi
