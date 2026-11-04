#!/usr/bin/env bash
set -euo pipefail
command -v gh >/dev/null || { echo 'Install gh first using setup.sh/setup.ps1.' >&2; exit 1; }
# Authentication is interactive and only occurs when this extra is explicitly invoked.
if ! gh auth status >/dev/null 2>&1; then gh auth login; fi
# Accept explicit extension repositories; do not install retired defaults.
for extension in "$@"; do
    case "$extension" in */*) ;; *) echo 'Extensions must use owner/repository syntax.' >&2; exit 2 ;; esac
    if ! gh extension list | grep -Fq "$extension"; then gh extension install "$extension"; fi
done
gh extension list
