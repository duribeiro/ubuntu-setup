#!/usr/bin/env bash
# Explicit optional installer; does not grant docker-group privileges automatically.
set -euo pipefail
ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
source "$ROOT/scripts/platform.sh"
DRY_RUN=0
case "${1:-}" in --dry-run) DRY_RUN=1 ;; '') ;; *) echo 'Usage: install-docker.sh [--dry-run]' >&2; exit 2 ;; esac
detect_platform
case "$DISTRO" in ubuntu|debian) ;; *) echo "Docker extra supports Ubuntu/Debian only; detected $DISTRO. No changes made." >&2; exit 1 ;; esac
init_privilege
if [ "$DRY_RUN" = 1 ]; then echo "Would configure Docker official $DISTRO repository for $ARCH and install Engine/Compose."; exit 0; fi
if command -v docker >/dev/null 2>&1 && docker compose version >/dev/null 2>&1; then echo 'Docker and Compose already installed.'; exit 0; fi
# shellcheck source=/dev/null
source /etc/os-release
: "${VERSION_CODENAME:?OS codename is required}"
install_packages ca-certificates curl
"${SUDO[@]}" install -m 0755 -d /etc/apt/keyrings
key=$(mktemp)
trap 'rm -f "$key"' EXIT
curl -fsSL "https://download.docker.com/linux/$DISTRO/gpg" -o "$key"
"${SUDO[@]}" install -m 0644 "$key" /etc/apt/keyrings/docker.asc
printf 'deb [arch=%s signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/%s %s stable\n' "$(dpkg --print-architecture)" "$DISTRO" "$VERSION_CODENAME" | "${SUDO[@]}" tee /etc/apt/sources.list.d/docker.list >/dev/null
APT_UPDATED=0
install_packages docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
docker --version
docker compose version
echo 'Use sudo docker, or review docker-group permissions before granting access.'
