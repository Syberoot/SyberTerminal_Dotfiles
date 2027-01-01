# fzf: the fuzzy finder (installed in step 2).
# It powers the Tab menu (fzf-tab plugin) and adds three key bindings:
#   Alt-R   search your command history
#   Ctrl-T  insert a file name found by fuzzy search
#   Alt-C   change into a folder found by fuzzy search
#
# History search is on Alt-R instead of fzf's default Ctrl-R, because Tabby
# uses Ctrl-R for "reconnect". To use another key, change '\er' below
# ('\er' = Alt-R, '^P' = Ctrl-P, ...). When atuin is installed (step 7), its
# search opens on Alt-R instead of the simpler fzf search.
if (( $+commands[fzf] )); then
  source <(fzf --zsh)
  if (( $+widgets[atuin-search-viins] )); then
    bindkey -M viins '\er' atuin-search-viins
    bindkey -M emacs '\er' atuin-search
  else
    bindkey -M viins '\er' fzf-history-widget
    bindkey -M emacs '\er' fzf-history-widget
  fi

  # fzf's script binds Tab to its own completion. We want the fzf-tab plugin
  # instead (configured in 40-plugins.zsh), so Tab is bound again here.
  bindkey -M viins '^I' _tab_smart_cd
  bindkey -M emacs '^I' _tab_smart_cd
fi
