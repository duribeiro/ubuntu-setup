#!/usr/bin/env bash
set -euo pipefail
ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
source "$ROOT/scripts/platform.sh"
DRY_RUN=0
SELECTED=()
for arg in "$@"; do
    case "$arg" in
        --dry-run) DRY_RUN=1 ;;
        python|py) SELECTED+=(python) ;;
        go|golang) SELECTED+=(go) ;;
        rust|rustc) SELECTED+=(rust) ;;
        --help|-h) echo 'Usage: install-languages.sh [--dry-run] python|go|rust ...'; exit 0 ;;
        *) echo "Unknown language: $arg" >&2; exit 2 ;;
    esac
done
if [ "${#SELECTED[@]}" = 0 ]; then echo 'Choose languages explicitly: python go rust'; exit 0; fi
detect_platform
[ "$PLATFORM" != windows ] || { echo 'Use winget for optional Windows languages.' >&2; exit 1; }
init_privilege
for lang in "${SELECTED[@]}"; do
    # Preserve working toolchains, especially rustup (conflicts with distro rustc).
    if [ "$lang" = rust ] && command -v rustc >/dev/null 2>&1 && command -v cargo >/dev/null 2>&1 && rustc --version >/dev/null 2>&1 && cargo --version >/dev/null 2>&1; then
        echo 'Rust/Cargo already available; preserving existing toolchain.'
        continue
    fi
    if [ "$lang" = go ] && command -v go >/dev/null 2>&1 && go version >/dev/null 2>&1; then
        echo 'Go already available; preserving existing toolchain.'
        continue
    fi
    case "$lang:$PM" in
        python:apt) install_packages python3 python3-pip python3-venv ;;
        python:pacman) install_packages python python-pip ;;
        python:brew) install_packages python3 ;;
        python:*) install_packages python3 python3-pip ;;
        go:apt) install_packages golang-go ;;
        go:dnf|go:zypper) install_packages go ;;
        go:*) install_packages go ;;
        rust:brew|rust:pacman) install_packages rust ;;
        rust:dnf|rust:apk) install_packages rust cargo ;;
        rust:*) install_packages rustc cargo ;;
    esac
done
