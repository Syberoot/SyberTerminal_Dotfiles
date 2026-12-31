# History, completion and shell options.

# --- History -----------------------------------------------------------------
# Kept outside $HOME in the XDG data directory.
HISTFILE="${XDG_DATA_HOME:-$HOME/.local/share}/zsh/history"
mkdir -p "${HISTFILE:h}" 2>/dev/null

HISTSIZE=100000                 # commands kept in memory
SAVEHIG=100000                  # commands written to the history file

setopt SHARE_HISTORY            # every open terminal shares the same history
setopt HIST_IGNORE_ALL_DUPS      # keep only the newest copy of each command
setopt HIST_IGNORE_SPACE        # a leading space means "do not record this"
setopt HIST_REDUCE_BLANKS       # squeeze repeated spaces before saving
setopt HIST_VERIFY              # `!cmd` shows the command before running it

# --- Completion --------------------------------------------------------------
# Must run BEFORE the plugins load (fzf-tab requires it).
# If you ever add a plugin that ships its own completions, add its completion
# directory to `fpath` above this block, e.g.:
#   fpath=(~/.cache/antidote/.../completions $fpath)
autoload -Uz compinit
compinit

# Case-insensitive matching
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
# Coloured file list in completion (uses dircolors' LS_COLORS)
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
# Group completions by type with a heading (no colour codes here: fzf-tab
# shows the headings and ignores colour codes)
zstyle ':completion:*' group-name ''
zstyle ':completion:*:descriptions' format '-- %d --'
# Keep zsh's own completion menu OFF. The fzf-tab plugin (40-plugins.zsh)
# needs this to read what you typed before it opens its fuzzy list.
zstyle ':completion:*' menu no
# Cache slow completions (apt, docker, ...)
zstyle ':completion:*' use-cache on
zstyle ':completion:*' cache-path "${XDG_CACHE_HOME:-$HOME/.cache}/zsh/zcompcache"

# Hidden folders (names starting with a dot) in `cd` and `pushd` completion.
# zsh hides them by default. This wrapper turns on "match dot-files" only while
# that completion runs, so nothing else changes (`rm *` still skips them).
_cd_with_hidden() {
  setopt localoptions globdots
  _cd "$@"
}
compdef _cd_with_hidden cd pushd

# --- Shell behaviour ---------------------------------------------------------
setopt AUTO_CD                  # typing a folder name enters it
setopt INTERACTIVE_COMMENTS     # allow comments in the interactive shell
setopt NO_BEEP                  # no terminal bell
setopt COMPLETE_IN_WORD         # complete from anywhere inside a word
setopt ALWAYS_TO_END            # jump to the end of the word after completing
