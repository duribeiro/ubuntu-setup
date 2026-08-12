#!/bin/bash
# Optional: installs Docker Engine + Docker Compose plugin via the official Docker repo.
# Usage: ./scripts/install-docker.sh
set -e

if command -v docker >/dev/null 2>&1; then
    echo "Docker is already installed: $(docker --version)"
    exit 0
fi

echo "=========================================================="
echo " Installing Docker Engine + Compose (official repo) "
echo "=========================================================="

echo "1. Adding Docker's official GPG key and repository..."
sudo apt-get update -qq
sudo apt-get install -y ca-certificates curl gnupg
sudo install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor --yes -o /etc/apt/keyrings/docker.gpg
sudo chmod a+r /etc/apt/keyrings/docker.gpg
# Docker package names use the same arch names as dpkg (amd64/arm64)
echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu $(. /etc/os-release && echo "$VERSION_CODENAME") stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

echo "2. Installing Docker Engine and plugins..."
sudo apt-get update -qq
sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

echo "3. Adding current user ($USER) to the docker group..."
sudo usermod -aG docker "$USER"

echo "=========================================================="
echo " Docker installed successfully!"
echo " $(docker --version)"
echo " $(docker compose version)"
echo "----------------------------------------------------------"
echo " The 'docker' group change takes effect on next login."
echo " Re-login or run: 'newgrp docker' to use docker without sudo."
echo "=========================================================="
