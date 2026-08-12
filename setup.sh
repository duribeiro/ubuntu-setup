#!/bin/bash
# ubuntu-setup script for productivity terminal environment
# Created by Antigravity AI, confirmed by User

set -e

echo "=========================================================="
echo " Starting Ubuntu Productivity Setup Script "
echo "=========================================================="

echo "1. System Update & Upgrade..."
sudo apt update && sudo apt upgrade -y

echo "2. Installing Base System Utilities (curl, wget, git, build-essential, nano, cron)..."
sudo apt install -y curl wget git build-essential nano cron

echo "2.1. Generating en_US.UTF-8 locale..."
sudo locale-gen en_US.UTF-8 >/dev/null 2>&1 || true
sudo update-locale LANG=en_US.UTF-8 >/dev/null 2>&1 || true

echo "3. Installing Terminal Utilities (zsh, eza, bat, fzf, zoxide, gh)..."
# In Ubuntu, 'bat' is installed as 'batcat' and 'fd-find' as 'fdfind'
sudo apt install -y zsh eza bat fzf zoxide gh fd-find ripgrep tldr git-delta

echo "3.1. Installing fastfetch..."
sudo apt install -y software-properties-common || true
sudo add-apt-repository ppa:zhangsongcui3371/fastfetch -y || true
sudo apt update
sudo apt install -y fastfetch || echo "Fastfetch installation failed, continuing..."

echo "3.2. Configuring tldr update script, cache and daily cron..."

mkdir -p "$HOME/.local/bin"

cat > "$HOME/.local/bin/tldr-update" << 'EOF'
#!/bin/bash
# Updates the tealdeer (tldr) pages cache.
# Tries the official downloader first; falls back to curl+unzip because
# some networks/proxies corrupt the tealdeer built-in download.
set -e

if tldr --update 2>/dev/null; then
    echo "[tldr-update] cache updated via official downloader."
    exit 0
fi

echo "[tldr-update] official downloader failed, using curl fallback..."
command -v unzip >/dev/null 2>&1 || sudo apt install -y unzip >/dev/null 2>&1 || true
curl -sL -o /tmp/tldr.zip "https://github.com/tldr-pages/tldr/releases/latest/download/tldr.zip"
rm -rf /tmp/tldr_pages
mkdir -p /tmp/tldr_pages "$HOME/.cache/tealdeer/tldr-pages"
unzip -qo /tmp/tldr.zip -d /tmp/tldr_pages
cp -rf /tmp/tldr_pages/* "$HOME/.cache/tealdeer/tldr-pages/"
rm -rf /tmp/tldr.zip /tmp/tldr_pages
echo "[tldr-update] cache updated via curl fallback."
EOF

chmod +x "$HOME/.local/bin/tldr-update"

# Enable tealdeer auto_update (primary attempt on networks with working downloader)
mkdir -p "$HOME/.config/tealdeer"
if [ ! -f "$HOME/.config/tealdeer/config.toml" ]; then
    tldr --seed-config > "$HOME/.config/tealdeer/config.toml" 2>/dev/null || true
fi
if grep -q '^\s*auto_update\s*=\s*false' "$HOME/.config/tealdeer/config.toml"; then
    sed -i 's/^\s*auto_update\s*=\s*false/auto_update = true/' "$HOME/.config/tealdeer/config.toml"
elif ! grep -q 'auto_update' "$HOME/.config/tealdeer/config.toml"; then
    printf '\n[updates]\nauto_update = true\n' >> "$HOME/.config/tealdeer/config.toml"
fi

# Seed the cache now
"$HOME/.local/bin/tldr-update"

# Schedule a daily refresh at 04:15 (removes any existing tldr-update line first)
crontab -l 2>/dev/null | grep -v 'tldr-update' | crontab -
(crontab -l 2>/dev/null; echo "15 4 * * * $HOME/.local/bin/tldr-update >> $HOME/.cache/tealdeer/update.log 2>&1") | crontab -
echo "tldr daily cron scheduled (04:15)."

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

echo ""
echo "=========================================================="
echo " Optional Extras (individual scripts in ./scripts/) "
echo "=========================================================="
echo " 1. Docker + Compose      (./scripts/install-docker.sh)"
echo " 2. Node multiple versions (./scripts/install-node-versions.sh)"
echo " 3. GitHub CLI extras      (./scripts/install-gh-extras.sh)"
echo " 4. Dev languages Python/Go/Rust (./scripts/install-languages.sh)"
echo " 0. Skip - I'll run them later manually"
echo "----------------------------------------------------------"
echo " Enter the numbers you want, separated by spaces (ex: '1 4'):"
read -r -p "> " -a EXTRAS

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

for choice in "${EXTRAS[@]}"; do
    case "$choice" in
        1) echo ">> Installing Docker + Compose..."; "$SCRIPT_DIR/scripts/install-docker.sh";;
        2) echo ">> Installing fnm (Node multiple versions)..."; "$SCRIPT_DIR/scripts/install-node-versions.sh";;
        3) echo ">> Setting up GitHub CLI extras..."; "$SCRIPT_DIR/scripts/install-gh-extras.sh";;
        4) echo ">> Installing Dev Languages (Python/Go/Rust)..."; "$SCRIPT_DIR/scripts/install-languages.sh";;
        0|"") echo ">> Skipping extras.";;
        *) echo ">> Unknown option: $choice (ignored)";;
    esac
done

echo "=========================================================="
echo " All done! Restart your terminal to use everything."
echo "=========================================================="
