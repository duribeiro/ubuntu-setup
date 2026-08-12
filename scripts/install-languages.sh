#!/bin/bash
# Optional: installs development languages (Python, Go, Rust).
# Usage: ./scripts/install-languages.sh
set -e

echo "=========================================================="
echo " Installing Development Languages (Python, Go, Rust) "
echo "=========================================================="

echo "1. Installing Python (pip + venv)..."
sudo apt-get update -qq
sudo apt-get install -y python3 python3-pip python3-venv

echo "2. Installing Go..."
sudo apt-get install -y golang-go

echo "3. Installing Rust (via rustup)..."
if command -v cargo >/dev/null 2>&1; then
    echo "Rust already installed: $(rustc --version)"
else
    sudo apt-get install -y rustup
    # Profile minimal avoids interactive prompts; installs stable toolchain
    rustup default stable --profile minimal -y || rustup default stable
fi

echo "=========================================================="
echo " Languages installed successfully!"
echo " $(python3 --version) | $(go version) | $(rustc --version)"
echo "=========================================================="
