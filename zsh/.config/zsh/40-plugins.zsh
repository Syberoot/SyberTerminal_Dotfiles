# ---------------------------------------------------------------------------
#  Plugin manager: antidote  (https://antidote.sh)
#
#    plugin list            ~/.zsh_plugins.txt          (tracked in this repo)
#    antidote itself        ~/.local/share/antidote     (cloned on first start)
#    downloaded plugins     ~/.cache/antidote          (not tracked, rebuilt)
#    generated loader file  ~/.cache/antidote/.zsh_plugins_bundle.zsh
# ---------------------------------------------------------------------------

# --- Settings that plugins read while they load (so they must come first) ---

# zsh-autosuggestions: suggest from history first, then from completion.
ZSH_AUTOSUGGEST_STRATEGY=(history completion)
# Do not suggest for long pasted text.
ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE=20

# zsh-vi-mode: copy/paste with the system clipboard, also over SSH and inside
# tmux (OSC 52 escape sequences - supported by most modern terminals and tmux
# >= 3.2 when its `set-clipboard` option is on).
ZVM_SYSTEM_CLIPBOARD_ENABLED=true
ZVM_CLIPBOARD_USE_OSC52=true

# zsh-vi-mode: leave insert mode by typing "jk" instead of Esc? Uncomment:
# ZVM_VI_INSERT_ESCAPE_BINDKEY=jk

# fzf-tab: Tab completion.
# While completing `cd`, show a tree of the highlighted folder on the right
# (eza is installed in step 2).
zstyle ':fzf-tab:complete:cd:*' fzf-preview \
  'eza --all --long --tree --level=2 --icons --header --color=always --group-directories-first -- $realpath'
# Tab moves to the next entry, Shift-Tab to the previous one.
zstyle ':fzf-tab:*' fzf-flags --bind=tab:down,shift-tab:up

# --- Load the plugins --------------------------------------------------------
_antidote_src="${XDG_DATA_HOME:-$HOME/.local/share}/antidote"

if [[ ! -e "$_antidote_src/antidote.zsh" ]]; then
  print "zsh: installing the antidote plugin manager ..."
  mkdir -p "${_antidote_src:h}"
  git clone --depth=1 https://github.com/mattmc3/antidote.git "$_antidote_src"
fi

if [[ -e "$_antidote_src/antidote.zsh" ]]; then
  source "$_antidote_src/antidote.zsh"
  # 1st argument: the plugin list
  # 2nd argument: the generated loader file (rebuilt when the list changes)
  antidote load "$HOME/.zsh_plugins.txt" \
    "${XDG_CACHE_HOME:-$HOME/.cache}/antidote/.zsh_plugins_bundle.zsh"
else
  print "zsh: antidote is missing (no git, or offline?) - plugins are disabled." >&2
fi

unset _antidote_src

# --- Bindings that need the plugins' widgets (so they must come after) -------

# zsh-history-substring-search: type the start of a command, then use
# Up/Down to walk through the matching history entries.
bindkey '^[[A' history-substring-search-up
bindkey '^[[B' history-substring-search-down

# Same on j/k in normal mode.
bindkey -M vicmd 'k' history-substring-search-up
bindkey -M vicmd 'j' history-substring-search-down

# Normal mode: vv opens the current command line in your editor ($EDITOR).
zvm_bindkey vicmd 'vv' zvm_vi_edit_command_line

# Tab right after a lone "cd" behaves like "cd ". Without this, zsh completes
# the word "cd" itself (the builtin command and the CDPATH variables).
_tab_smart_cd() {
  setopt localoptions extendedglob
  if [[ "$CURSOR" -eq "$#BUFFER" && "$BUFFER" == [[:space:]]#(#i)(cd|pushd) ]]; then
    BUFFER+=" "
    (( CURSOR++ ))
  fi
  if (( $+widgets[fzf-tab-complete] )); then
    zle fzf-tab-complete
  else
    zle expand-or-complete
  fi
}
zle -N _tab_smart_cd
# The Tab key is bound to this widget in tools/fzf.zsh, because fzf's own
# integration script binds Tab last and would otherwise take it over.
