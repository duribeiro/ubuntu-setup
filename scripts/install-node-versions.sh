#!/usr/bin/env bash
set -euo pipefail
ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
source "$ROOT/scripts/platform.sh"
DRY_RUN=0
case "${1:-}" in --dry-run) DRY_RUN=1 ;; '') ;; *) echo 'Usage: install-node-versions.sh [--dry-run]' >&2; exit 2 ;; esac
detect_platform
[ "$PLATFORM" != windows ] || { echo 'Use winget install Schniz.fnm on Windows.' >&2; exit 1; }
if [ "$PLATFORM" = linux ]; then
    case "$ARCH:$DISTRO" in
        *:alpine) echo 'fnm prebuilt binaries require glibc; use distro Node on Alpine.' >&2; exit 1 ;;
        amd64:*|arm64:*|armhf:*) ;;
        *) echo "fnm has no configured prebuilt binary for $ARCH." >&2; exit 1 ;;
    esac
fi
if [ "$DRY_RUN" = 1 ]; then echo "Would install fnm for $PLATFORM/$ARCH and configure zsh initialization."; exit 0; fi
if ! command -v fnm >/dev/null 2>&1 && [ ! -x "$HOME/.local/share/fnm/fnm" ]; then
    command -v curl >/dev/null && command -v unzip >/dev/null || { echo 'Install curl and unzip first.' >&2; exit 1; }
    installer=$(mktemp)
    trap 'rm -f "$installer"' EXIT
    curl -fsSL https://fnm.vercel.app/install -o "$installer"
    bash "$installer" --skip-shell --install-dir "$HOME/.local/share/fnm"
fi
# fnm is an executable, not a shell script to source.
python3 "$ROOT/scripts/managed-block.py" "$HOME/.zshrc" "$ROOT/assets/productivity.zsh"
echo 'fnm ready. Open zsh, then run: fnm install --lts'
