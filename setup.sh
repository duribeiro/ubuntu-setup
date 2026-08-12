#!/bin/bash
# ubuntu-setup script for productivity terminal environment
# Created by Antigravity AI, confirmed by User

set -e

echo "=========================================================="
echo " Starting Ubuntu Productivity Setup Script "
echo "=========================================================="

echo "1. System Update & Upgrade..."
sudo apt update && sudo apt upgrade -y

echo "2. Installing Base System Utilities (curl, wget, git, build-essential, nano)..."
sudo apt install -y curl wget git build-essential nano

echo "3. Installing Terminal Utilities (zsh, eza, bat, fzf, zoxide, gh)..."
# In Ubuntu, 'bat' is installed as 'batcat' and 'fd-find' as 'fdfind'
sudo apt install -y zsh eza bat fzf zoxide gh fd-find ripgrep tldr git-delta

echo "3.1. Installing fastfetch..."
sudo apt install -y software-properties-common || true
sudo add-apt-repository ppa:zhangsongcui3371/fastfetch -y || true
sudo apt update
sudo apt install -y fastfetch || echo "Fastfetch installation failed, continuing..."

echo "3.2. Configuring tldr cache..."
if tldr --update 2>/dev/null; then
    echo "tldr cache updated."
else
    # Fallback: some networks/proxies break the tealdeer built-in download
    sudo apt install -y unzip >/dev/null 2>&1 || true
    curl -sL -o /tmp/tldr.zip "https://github.com/tldr-pages/tldr/releases/latest/download/tldr.zip"
    mkdir -p "$HOME/.cache/tealdeer/tldr-pages"
    unzip -qo /tmp/tldr.zip -d /tmp/tldr_pages
    cp -r /tmp/tldr_pages/* "$HOME/.cache/tealdeer/tldr-pages/"
    rm -rf /tmp/tldr.zip /tmp/tldr_pages
    echo "tldr cache configured via fallback."
fi

echo "4. Installing Node.js & npm (Latest LTS)..."
# Setting up NodeSource for the latest LTS version
curl -fsSL https://deb.nodesource.com/setup_lts.x | sudo -E bash -
sudo apt install -y nodejs

echo "6. Changing Default Shell to Zsh..."
if [ "$SHELL" != "/usr/bin/zsh" ]; then
    sudo chsh -s $(which zsh) $USER
fi

echo "7. Installing Oh My Zsh..."
if [ ! -d "$HOME/.oh-my-zsh" ]; then
    # Unattended install so the script doesn't pause to enter zsh immediately
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
fi

echo "8. Installing Zsh Plugins (zsh-autosuggestions, zsh-syntax-highlighting)..."
ZSH_CUSTOM=${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}
if [ ! -d "$ZSH_CUSTOM/plugins/zsh-autosuggestions" ]; then
    git clone https://github.com/zsh-users/zsh-autosuggestions $ZSH_CUSTOM/plugins/zsh-autosuggestions
fi
if [ ! -d "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting" ]; then
    git clone https://github.com/zsh-users/zsh-syntax-highlighting.git $ZSH_CUSTOM/plugins/zsh-syntax-highlighting
fi

echo "9. Configuring ~/.zshrc..."

# Find the zshrc file and backup
if [ -f "$HOME/.zshrc" ]; then
    cp "$HOME/.zshrc" "$HOME/.zshrc.backup-setup"
fi

cat << 'EOF' > "$HOME/.zshrc"
# Locale Settings to fix cursor overlapping in integrated terminals
export LC_ALL=en_US.UTF-8
export LANG=en_US.UTF-8

# Custom PATH Configuration
export PATH="$HOME/.local/bin:$HOME/bin:/usr/local/bin:$PATH"

# Path to oh-my-zsh installation.
export ZSH="$HOME/.oh-my-zsh"

# Theme: Travei no robbyrussell para evitar o bug de digitação do autosuggestions com temas exóticos
ZSH_THEME="robbyrussell"

# Plugins
plugins=(git zsh-autosuggestions zsh-syntax-highlighting)
source $ZSH/oh-my-zsh.sh

# Productivity Aliases
alias update="sudo apt update && sudo apt upgrade -y"
alias ls="eza"
alias ll="eza -l"
alias la="eza -a"
alias lla="eza -la"
alias tree="eza --tree"
alias fd="fdfind"
alias cat="batcat"

# Use delta as a better pager for git
git config --global core.pager "delta"
git config --global interactive.diffFilter "delta --color-only"

# Initialize zoxide
eval "$(zoxide init zsh)"

# Run fastfetch to show system info when terminal opens
fastfetch
EOF

echo "=========================================================="
echo " Setup Complete! "
echo " Please log out and log back in, or restart your terminal,"
echo " to start using Zsh with Oh My Zsh and your new tools."
echo "=========================================================="
