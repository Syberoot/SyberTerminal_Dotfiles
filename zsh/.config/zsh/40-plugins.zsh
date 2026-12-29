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
