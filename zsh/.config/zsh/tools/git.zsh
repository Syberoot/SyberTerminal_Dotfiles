# git, lazygit and the GitHub CLI (installed in step 5).
# git settings:    ~/.gitconfig          (package git/), private part: ~/.gitconfig.local
# lazygit settings: ~/.config/lazygit/config.yml (package lazygit/)

if (( $+commands[delta] )); then
  # Nicer colours and line numbers in `git log`, `git show`, `git diff`.
  # Without git-delta, git keeps its normal pager, so nothing breaks.
  export GIT_PAGER=delta
fi

if (( $+commands[lazygit] )); then
  alias lg='lazygit'
fi

# GitHub CLI (gh): log in once with `gh auth login`.
# To let git use gh for HTTPS repositories (SSH repositories need nothing):
#   gh auth setup-git
