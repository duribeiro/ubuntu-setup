#!/bin/bash
# Optional: configures GitHub CLI authentication and useful extensions.
# Usage: ./scripts/install-gh-extras.sh
set -e

if ! command -v gh >/dev/null 2>&1; then
    echo "gh is not installed. Run ./setup.sh first or: sudo apt install -y gh"
    exit 1
fi

echo "=========================================================="
echo " GitHub CLI setup & extensions "
echo "=========================================================="

echo "1. Checking authentication..."
if gh auth status >/dev/null 2>&1; then
    echo "Already authenticated as: $(gh api user --jq .login)"
else
    echo "Running 'gh auth login' (follow the prompts)..."
    gh auth login
fi

echo "2. Installing official extensions..."
if ! gh extension list | grep -q gh-copilot; then
    echo "Installing gh-copilot (AI assistant in the terminal)..."
    gh extension install github/gh-copilot || echo "gh-copilot install failed, continuing..."
fi

echo "3. Listing installed extensions..."
gh extension list || true

echo "=========================================================="
echo " GitHub CLI ready!"
echo "----------------------------------------------------------"
echo " Useful commands:"
echo "   gh repo view <owner/repo>   # view a repo"
echo "   gh repo clone <owner/repo>  # clone a repo"
echo "   gh pr create                # create a pull request"
echo "   gh issue list               # list issues"
echo "   gh copilot suggest          # ask copilot for help"
echo "=========================================================="
