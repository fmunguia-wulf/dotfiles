# Plain bash aliases for machines where the default shell setup should stay untouched
# (GA clusters: cybele, omega, somega). Loaded via `install.sh --aliases`.
[ -d "$HOME/.local/bin" ] && export PATH="$HOME/.local/bin:$PATH"

alias c='clear'
alias h='history'
alias j='jobs'
alias p='ps aux'
alias e='exit'
alias g='git'
alias s='source'
alias ta='tmux attach'
alias tn='tmux new -s'
alias tl='tmux ls'
alias rm='rm -i'
alias cp='cp -i'
alias mv='mv -i'
alias ls='ls --color=auto'
alias ll='ls -lh --color=auto'

case "$(hostname)" in
    *omega*)
        alias cscratch='cd /cscratch/$USER'
        alias duh='du -sh *'
        alias dfh='df -h'
        ;;
esac
