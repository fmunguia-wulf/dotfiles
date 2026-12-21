#!/bin/bash
set -e
echo "Installing dotfiles..."

DOTFILES="$HOME/dotfiles"
STAMP=$(date +%Y%m%d%H%M%S)

link() {
    local src="$DOTFILES/$1" dst="$HOME/$1"
    if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then
        return # already linked, nothing to do
    fi
    if [ -e "$dst" ] || [ -L "$dst" ]; then
        mv "$dst" "$dst.backup.$STAMP"
        echo "backed up existing ~/$1 -> $1.backup.$STAMP"
    fi
    ln -s "$src" "$dst"
    echo "linked $1"
}

if [ "${1:-}" = "--aliases" ]; then
    # Minimal mode for clusters (cybele, omega, somega): keep the system's default
    # .bashrc/.bash_profile/prompt, only source a plain aliases file from this repo.
    # Nothing is symlinked, replaced, or installed.
    BASHRC="$HOME/.bashrc"
    touch "$BASHRC"
    if grep -q "dotfiles/aliases-basic.sh" "$BASHRC"; then
        echo "aliases already hooked into ~/.bashrc"
    else
        printf '\n[ -f ~/dotfiles/aliases-basic.sh ] && . ~/dotfiles/aliases-basic.sh\n' >> "$BASHRC"
        echo "added aliases-basic.sh hook to ~/.bashrc"
    fi
    echo ""
    echo "Done! Run: source ~/.bashrc"
    exit 0
fi

link .zshrc
link .p10k.zsh
link .zprofile
link .bashrc
link .bash_profile
link .gitconfig

if [ "$(uname)" = "Darwin" ]; then
    echo ""
    echo "Installing fonts..."
    mkdir -p ~/Library/Fonts
    cp "$DOTFILES"/fonts/*.ttf ~/Library/Fonts/
    command -v brew &>/dev/null && brew install --cask font-mononoki-nerd-font 2>/dev/null || true

    if command -v brew &>/dev/null; then
        echo ""
        echo "Installing CLI tools..."
        brew install fzf eza bat ripgrep btop zoxide powerlevel10k neovim tree-sitter-cli fd git-lfs
    fi
elif command -v fc-cache &>/dev/null; then
    # Linux desktop (Cybele via NoMachine, etc.) -- headless cluster nodes
    # have no fc-cache and skip this harmlessly.
    echo ""
    echo "Installing fonts..."
    mkdir -p ~/.local/share/fonts
    cp "$DOTFILES"/fonts/*.ttf ~/.local/share/fonts/
    fc-cache -f ~/.local/share/fonts >/dev/null
fi

echo ""
echo "Done! Restart your terminal."
echo ""
echo "For Neovim setup:"
echo "git clone -b dev https://github.com/fmunguia-wulf/kickstart.nvim.git ~/.config/nvim"
