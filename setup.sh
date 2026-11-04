#!/usr/bin/env bash
set -euo pipefail
ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
source "$ROOT/scripts/platform.sh"
DRY_RUN=0
UPGRADE=0
CHANGE_SHELL=0
for arg in "$@"; do
    case "$arg" in
        --dry-run) DRY_RUN=1 ;;
        --upgrade) UPGRADE=1 ;;
        --change-shell) CHANGE_SHELL=1 ;;
        --help|-h) echo 'Usage: bash setup.sh [--dry-run] [--upgrade] [--change-shell]'; exit 0 ;;
        *) echo "Unknown option: $arg" >&2; exit 2 ;;
    esac
done
detect_platform
echo "Platform: $PLATFORM / $DISTRO / $ARCH / $PM"
if [ "$PLATFORM" = windows ]; then
    command -v pwsh >/dev/null || { echo 'Run setup.ps1 from PowerShell 7.' >&2; exit 1; }
    args=(); [ "$DRY_RUN" = 0 ] || args+=(-DryRun)
    exec pwsh -NoProfile -File "$ROOT/setup.ps1" "${args[@]}"
fi
init_privilege
case "$PM" in
    apt) packages=(curl wget git build-essential nano zsh unzip fzf zoxide bat fd-find ripgrep python3 python3-venv) ;;
    dnf) packages=(curl wget git gcc gcc-c++ make nano zsh unzip fzf zoxide bat fd-find ripgrep python3) ;;
    pacman) packages=(curl wget git base-devel nano zsh unzip fzf zoxide bat fd ripgrep python) ;;
    zypper) packages=(curl wget git gcc gcc-c++ make nano zsh unzip fzf zoxide bat fd ripgrep python3) ;;
    apk) packages=(curl wget git build-base nano zsh unzip fzf zoxide bat fd ripgrep python3) ;;
    brew) packages=(wget git nano zsh unzip fzf zoxide bat fd ripgrep python3 gh eza git-delta tealdeer fastfetch) ;;
esac
install_packages "${packages[@]}"
# NodeSource and other providers may bundle npm; avoid conflicting npm packages.
if ! command -v node >/dev/null 2>&1; then
    case "$PM" in brew) install_packages node ;; *) install_packages nodejs ;; esac
fi
if ! command -v npm >/dev/null 2>&1; then install_packages npm; fi
if [ "$PM" != brew ]; then
    for package in gh eza git-delta tealdeer fastfetch; do
        install_packages "$package" || echo "Optional package unavailable: $package" >&2
    done
fi
if [ "$UPGRADE" = 1 ]; then upgrade_packages; fi
if [ "$DRY_RUN" = 1 ]; then
    echo 'Would install Oh My Zsh/plugins and update managed ~/.zshrc block (with backup).'
    exit 0
fi
if [ ! -d "$HOME/.oh-my-zsh" ]; then
    git clone --depth=1 https://github.com/ohmyzsh/ohmyzsh.git "$HOME/.oh-my-zsh"
fi
custom=${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}
mkdir -p "$custom/plugins"
for plugin in zsh-autosuggestions zsh-syntax-highlighting; do
    if [ ! -d "$custom/plugins/$plugin" ]; then
        git clone --depth=1 "https://github.com/zsh-users/$plugin.git" "$custom/plugins/$plugin"
    fi
done
python3 "$ROOT/scripts/managed-block.py" "$HOME/.zshrc" "$ROOT/assets/productivity.zsh"
if [ "$CHANGE_SHELL" = 1 ] && [ "${SHELL:-}" != "$(command -v zsh)" ]; then
    "${SUDO[@]}" chsh -s "$(command -v zsh)" "$(id -un)"
fi
echo 'Setup complete. Open zsh to use the tools. Extras: see scripts/ and README.md.'
