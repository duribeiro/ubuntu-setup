#!/bin/bash
# Optional: installs fnm (Fast Node Manager) to switch between multiple Node versions.
# Usage: ./scripts/install-node-versions.sh
set -e

if command -v fnm >/dev/null 2>&1; then
    echo "fnm is already installed: $(fnm --version)"
    exit 0
fi

echo "=========================================================="
echo " Installing fnm (Fast Node Manager) "
echo "=========================================================="

echo "1. Installing fnm via official installer..."
curl -fsSL https://fnm.vercel.app/install | bash

echo "2. Ensuring fnm is initialized in ~/.zshrc..."
ZSHRC="$HOME/.zshrc"
if [ -f "$ZSHRC" ] && ! grep -q 'fnm env' "$ZSHRC"; then
    printf '\n# fnm - manage multiple Node.js versions\nsource "$HOME/.local/share/fnm/fnm" --use-on-cd\n' >> "$ZSHRC"
    echo "Added fnm initialization to ~/.zshrc"
fi

echo "=========================================================="
echo " fnm installed successfully!"
echo "----------------------------------------------------------"
echo " Usage (open a NEW terminal first):"
echo "   fnm list-remote          # list available Node versions"
echo "   fnm install --lts        # install the latest LTS"
echo "   fnm install 20           # install a specific version"
echo "   fnm use 20               # switch version for this shell"
echo "   fnm default 20           # set a default for new shells"
echo "=========================================================="
