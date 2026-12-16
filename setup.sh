#!/bin/bash
if ! command -v git &>/dev/null; then
    echo "git missing, installing..."
    sudo pacman -S --noconfirm --needed git
fi
git clone https://github.com/arty-hlr/.dotfiles_arch.git "$HOME/.dotfiles"
cd "$HOME/.dotfiles"
./arch_install.sh
