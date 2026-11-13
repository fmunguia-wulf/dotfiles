# Sourced by both .zshrc and .bashrc. Must stay POSIX-sh compatible --
# no zsh-only syntax (setopt, (%):-%n, etc). Every external tool is
# guarded with command -v so this is safe on a machine that has none
# of them.

export PATH="$HOME/.local/bin:$PATH"

# --- Threading ---------------------------------------------------------
export OPENBLAS_NUM_THREADS=1
export GOTO_NUM_THREADS=1
export OMP_NUM_THREADS=1

# --- Aliases -------------------------------------------------------------
alias c="clear"
alias h="history"
alias j="jobs"
alias p="ps aux"
alias e="exit"
alias v="vim"
alias vi="nvim"
alias g="git"
alias s="source"
alias research="cd ~/Documents/research"
alias jdev="cd ~/.julia/dev"
alias ta="tmux attach"
alias tn="tmux new -s"
alias tl="tmux ls"

# --- Better aliases (guarded -- no-op if tool is absent) ----------------
# NERSC ThinLinc's MATE Terminal (source IP in NERSC's own 128.55.0.0/16,
# see .zshrc) can't render Nerd Font icon glyphs -- fall back to eza
# without --icons there instead of boxes-for-characters.
case "${SSH_CONNECTION%% *}" in
    128.55.*) _dotfiles_no_icons=1 ;;
    *) _dotfiles_no_icons=0 ;;
esac
if [ "$_dotfiles_no_icons" = 1 ]; then
    command -v eza &>/dev/null && alias ls='eza' && alias ll='eza -la'
else
    command -v eza &>/dev/null && alias ls='eza --icons' && alias ll='eza --icons -la'
fi
unset _dotfiles_no_icons
command -v bat    &>/dev/null && alias cat='bat --paging=never'
command -v rg     &>/dev/null && alias grep='rg'
command -v btop   &>/dev/null && alias top='btop'
# $SHELL is the login shell, not necessarily this process (e.g. after the
# MATE-detection exec in .zshrc hands off zsh -> bash) -- ask the running
# process directly instead. ps -o comm= can carry a login-shell leading
# "-" (macOS does; Linux's /proc-backed comm usually doesn't), strip it.
#
# Only for interactive shells: scripts that source this file (e.g. NERSC's
# `take`) run with comm=<script name>, which made `zoxide init take` fail.
if [[ $- == *i* ]] && command -v zoxide &>/dev/null; then
    _zoxide_shell="$(ps -p $$ -o comm= | sed 's/^-//')"
    case "$_zoxide_shell" in
        bash|zsh) eval "$(zoxide init "$_zoxide_shell")" ;;
    esac
    unset _zoxide_shell
fi

# --- juliaup -------------------------------------------------------------
if [ -d "$HOME/.juliaup/bin" ]; then
    PATH="$HOME/.juliaup/bin:$PATH"
    export PATH
fi

# --- Local, machine-specific overrides (gitignored, see local.sh.example) --
[ -f "$HOME/dotfiles/local.sh" ] && . "$HOME/dotfiles/local.sh"

# --- Safety + ls fallback (universal, not eza-dependent) -------------------
alias rm='rm -i'
alias cp='cp -i'
alias mv='mv -i'
command -v eza &>/dev/null || alias ls='ls --color=auto'
command -v eza &>/dev/null || alias ll='ls -lh --color=auto'
