#!/bin/bash

# Relink dotfiles as hard links into $HOME.
# Rationale: a git pull rewrites files in ~/.dotfiles, which breaks symlinks
# pointing at repo paths; hard links keep working as long as content matches,
# and re-running this script re-establishes them after a pull.

cur="$HOME/.dotfiles"

function make_ln {
    # skip if already hard-linked to the repo file (same inode)
    if [[ -f $1 && $(stat -c %i "$1") == $(stat -c %i "$2") ]]; then
        echo "ok (already linked): $1"
        return
    fi
    rm -f "$1"
    ln "$2" "$1" && echo "linked: $1"
}

function do_diff {
    diff "$1" "$2"
}

make_ln "$cur/.vimrc" "$HOME/.vimrc"
make_ln "$cur/.tmux.conf" "$HOME/.tmux.conf"
make_ln "$cur/.bashrc" "$HOME/.bashrc"
make_ln "$cur/.bash_aliases" "$HOME/.bash_aliases"
make_ln "$cur/.inputrc" "$HOME/.inputrc"
make_ln "$cur/i3_config" "$HOME/.config/i3/config"
make_ln "$cur/i3status_config" "$HOME/.config/i3status/config"
mkdir -p "$HOME/.config/gtk-3.0"
make_ln "$cur/gtk-3.0-settings.ini" "$HOME/.config/gtk-3.0/settings.ini"
