#!/bin/bash

# Runs as the invoking user; sudo is used inline only where root is required
if [[ $EUID -eq 0 ]]; then
    echo "Do not run as root — run as your user (sudo is used internally where needed)"
    exit 1
fi

cur="$HOME/.dotfiles"

if [[ -e $HOME/current_stage ]]
then
    stage=$(cat $HOME/current_stage)
else
    stage=1
fi

# STAGE 1 — desktop stack (run from TTY). Reboot afterwards.
if [[ $stage == 1 ]]
then
    # MATE desktop + X + display manager (i3 replaces marco as WM in stage 2)
    sudo pacman -Syyu --noconfirm
    sudo pacman -S --noconfirm --needed mate mate-terminal xorg-server xorg-xinit lightdm lightdm-gtk-greeter
    # mate-terminal profile (applies before first login)
    dconf load /org/mate/terminal/ < $cur/mate-terminal-profile.bckp
    # dark theme for GTK apps (nemo, caja, ...) and the marco window manager
    gsettings set org.mate.interface gtk-theme "Kali-Dark"
    gsettings set org.mate.Marco.general theme "Kali-Dark"
    # wallpaper (MATE sessions; i3 sessions use feh in i3_config instead)
    gsettings set org.mate.background picture-filename "$HOME/.dotfiles/wallpaper.jpg"
    gsettings set org.mate.background picture-options "zoom"
    # dark preference for libadwaita/portal-aware apps
    gsettings set org.gnome.desktop.interface color-scheme "prefer-dark"
    # keyboard layouts: us + fr, switch with Win+Space (like Windows)
    gsettings set org.mate.peripherals-keyboard-xkb.kbd layouts "['us', 'fr']"
    gsettings set org.mate.peripherals-keyboard-xkb.kbd options "['grp\tgrp:win_space', 'grp\tgrp:win_space_toggle']"
    echo -n 2 > $HOME/current_stage
    echo "Log into the MATE session and run stage 2 from a terminal there."
    sudo systemctl enable --now lightdm
    exit
fi

# STAGE 2 — packages + i3 handoff (run from within the MATE session). Reboot afterwards.
if [[ $stage == 2 ]]
then
    sudo pacman --noconfirm -Syyu
    sudo pacman --noconfirm -S base-devel vim i3 i3status dmenu xclip less py3status
    gsettings set org.mate.peripherals-touchpad natural-scroll true
    gsettings set org.mate.peripherals-touchpad tap-to-click true
    gsettings set org.mate.peripherals-touchpad vertical-edge-scrolling true
    gsettings set org.mate.peripherals-touchpad vertical-two-finger-scrolling true
    gsettings set org.mate.peripherals-touchpad horizontal-edge-scrolling false
    gsettings set org.mate.peripherals-touchpad horizontal-two-finger-scrolling true
    mkdir -p $HOME/.config/i3
    mkdir -p $HOME/.config/i3status
    ln -f $cur/i3_config $HOME/.config/i3/config
    ln -f $cur/i3status_config $HOME/.config/i3status/config
    gsettings set org.mate.session.required-components windowmanager "'i3'"
    gsettings set org.mate.session required-components-list "['windowmanager']"
    gsettings set org.mate.interface gtk-decoration-layout ""
    echo -n 3 > $HOME/current_stage
    echo "Log out now, then log into the i3 session"
    exit
fi

# STAGE 3 — everything else (run from within the i3 session). No reboot needed.
if [[ $stage == 3 ]]
then
    sudo pacman --noconfirm -S openbsd-netcat net-tools wget imagemagick gimp tmux ranger cmake gparted htop bc mlocate uv freerdp nodejs npm rustup xclip flameshot copyq firefox nemo feh tree ufw tigervnc rsync dnsutils obsidian unzip rofi rofimoji noto-fonts-emoji xdotool
    # one-time stable toolchain (rustup installs nothing by default)
    rustup default stable >/dev/null 2>&1 || echo "WARNING: rustup default stable failed — run it manually"
    # yay is AUR-only on Arch: bootstrap it from the AUR with makepkg
    if ! command -v yay &>/dev/null; then
        rm -rf /tmp/yay-build
        git clone -q https://aur.archlinux.org/yay.git /tmp/yay-build
        (cd /tmp/yay-build && makepkg -si --noconfirm)
    fi
    # AUR builds are verbose: log everything, show only a summary, tail on failure
    yay -S --noconfirm powerline-fonts-git slack-desktop kali-themes > /tmp/yay-install.log 2>&1 \
        && echo "AUR packages installed (full log: /tmp/yay-install.log)" || { echo "AUR install FAILED — last 40 lines:"; tail -40 /tmp/yay-install.log; exit 1; }
    sudo ln -f $cur/i3lock_once /usr/bin/i3lock_once
    sudo cp $cur/i3lock_once@.service /etc/systemd/system/
    sudo systemctl enable i3lock_once@$USER.service
    sudo systemctl enable fstrim.timer
    # Firefox: default to the built-in Dark theme for new profiles via policies.json
    # (autoconfig.js no longer works on recent Firefox — tested on 162)
    sudo mkdir -p /etc/firefox/policies
    sudo cp $cur/firefox-policies.json /etc/firefox/policies/policies.json
    # .vimrc (vim-plug)
    ln -f $cur/.vimrc $HOME/.vimrc
    curl -fLo $HOME/.vim/autoload/plug.vim --create-dirs https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim
    vim +PlugInstall +qall
    # pre-install coc extensions (otherwise they install on first vim launch)
    vim +"CocInstall -sync coc-pyright coc-sh coc-json coc-clangd coc-rust-analyzer coc-yaml coc-json" +qall >/dev/null 2>&1 \
        || echo "WARNING: coc extension pre-install failed — they will install on first vim launch"
    # .tmux.conf
    [ -d $HOME/.tmux/plugins/tpm ] || git clone https://github.com/tmux-plugins/tpm $HOME/.tmux/plugins/tpm
    [ -d $HOME/.tmux-themepack ] || git clone https://github.com/jimeh/tmux-themepack.git $HOME/.tmux-themepack
    ln -f $cur/.tmux.conf $HOME/.tmux.conf
    # .bashrc
    rm -f $HOME/.bashrc
    ln -f $cur/.bashrc $HOME/.bashrc
    ln -f $cur/.bash_aliases $HOME/.bash_aliases
    ln -f $cur/.inputrc $HOME/.inputrc
    # GTK3 settings for i3 sessions (no mate-settings-daemon there); MATE sessions use gsettings instead
    mkdir -p $HOME/.config/gtk-3.0
    ln -f $cur/gtk-3.0-settings.ini $HOME/.config/gtk-3.0/settings.ini
    # copyq
    copyq 2> /dev/null &
    copyq config autostart true
    copyq config navigation_style 1
    # flameshot
    flameshot 2> /dev/null &
    flameshot config -a true
    flameshot config -n false
    # tmux
    export TMUX_PLUGIN_MANAGER_PATH="$HOME/.tmux/plugins/"
    tmux new-session -d
    tmux source $HOME/.tmux.conf
    $HOME/.tmux/plugins/tpm/bin/install_plugins || echo "WARNING: tpm install_plugins failed — re-run stage 3 or prefix+I"
    # tmux-fingers ships no binary: fetch the prebuilt one to skip its interactive wizard
    FINGERS_DIR=$HOME/.tmux/plugins/tmux-fingers
    if [ -d $FINGERS_DIR ] && [ ! -x $FINGERS_DIR/bin/tmux-fingers ]; then
        bash $FINGERS_DIR/install-wizard.sh download-binary >/dev/null 2>&1 \
            && echo "tmux-fingers binary installed" \
            || echo "WARNING: tmux-fingers binary download failed — complete the wizard with prefix+F"
    fi
    tmux kill-server

    rm $HOME/current_stage

    # firewall: installed but deliberately NOT enabled — think about your rules first
    echo ""
    echo "=== ufw is installed but disabled ==="
    echo "Before enabling, decide your rules. Typical laptop setup:"
    echo "  sudo ufw default deny incoming"
    echo "  sudo ufw default allow outgoing"
    echo "  sudo ufw allow 22/tcp      # only if you want sshd reachable"
    echo "Then: sudo ufw enable"

    # git identity for this repo (repo-local only, not global)
    git -C $HOME/.dotfiles config user.name "arty-hlr"
    git -C $HOME/.dotfiles config user.email "flrn.pjd@protonmail.com"
    # use SSH for pushing (HTTPS would ignore the SSH key and demand a token)
    git -C $HOME/.dotfiles remote set-url origin git@github.com:arty-hlr/.dotfiles_arch.git

    echo ""
    echo "=== GitHub push access ==="
    echo "To push from this machine, create an SSH key pair and add the public key"
    echo "to your GitHub account (Settings > SSH and GPG keys):"
    echo "  ssh-keygen -t ed25519 -C flrn.pjd@protonmail.com"
    echo "  cat ~/.ssh/id_ed25519.pub"
    echo "Then accept GitHub's host key once: ssh-keyscan -t ed25519 github.com >> ~/.ssh/known_hosts"
    echo "and verify with: ssh -T git@github.com"
fi
