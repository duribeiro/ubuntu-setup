#!/usr/bin/env bash
# Shared detection and package operations; compatible with Bash 3.2+.
detect_platform() {
    local kernel machine info
    kernel=$(uname -s)
    machine=$(uname -m)
    case "$machine" in
        x86_64|amd64) ARCH=amd64 ;;
        aarch64|arm64) ARCH=arm64 ;;
        armv7*|armv6*) ARCH=armhf ;;
        i?86) ARCH=x86 ;;
        ppc64le|riscv64|s390x) ARCH=$machine ;;
        *) echo "Unsupported architecture: $machine" >&2; return 1 ;;
    esac
    case "$kernel" in
        Linux)
            PLATFORM=linux
            info=${SETUP_OS_RELEASE:-/etc/os-release}
            [ -r "$info" ] || { echo 'Cannot read os-release' >&2; return 1; }
            DISTRO=$(sed -n 's/^ID=//p' "$info" | tr -d '\042\047')
            case "$DISTRO" in
                ubuntu|debian|linuxmint|pop|raspbian|kali) PM=apt ;;
                fedora|rhel|centos|rocky|almalinux) PM=dnf ;;
                arch|manjaro|endeavouros) PM=pacman ;;
                opensuse*|sles) PM=zypper ;;
                alpine) PM=apk ;;
                *) echo "Unsupported distribution: $DISTRO" >&2; return 1 ;;
            esac ;;
        Darwin) PLATFORM=macos; DISTRO=macos; PM=brew ;;
        MINGW*|MSYS*|CYGWIN*) PLATFORM=windows; DISTRO=windows; PM=winget ;;
        *) echo "Unsupported operating system: $kernel" >&2; return 1 ;;
    esac
    command -v "$PM" >/dev/null || { echo "Package manager required: $PM" >&2; return 1; }
}
run() {
    if [ "${DRY_RUN:-0}" = 1 ]; then printf '[dry-run]'; printf ' %q' "$@"; printf '\n'; else "$@"; fi
}
init_privilege() {
    SUDO=()
    if [ "$PM" = brew ]; then
        [ "$(id -u)" != 0 ] || { echo 'Run Homebrew as a regular user.' >&2; return 1; }
    elif [ "$(id -u)" != 0 ]; then
        if [ "${DRY_RUN:-0}" != 1 ]; then command -v sudo >/dev/null || { echo 'sudo required.' >&2; return 1; }; fi
        SUDO=(sudo)
    fi
}
install_packages() {
    case "$PM" in
        apt) if [ "${APT_UPDATED:-0}" = 0 ]; then run "${SUDO[@]}" apt-get update || return; APT_UPDATED=1; fi
             run "${SUDO[@]}" apt-get install -y "$@" ;;
        dnf) run "${SUDO[@]}" dnf install -y "$@" ;;
        pacman) if [ "${PACMAN_SYNCED:-0}" = 0 ]; then run "${SUDO[@]}" pacman -Syu --noconfirm || return; PACMAN_SYNCED=1; fi
                run "${SUDO[@]}" pacman -S --needed --noconfirm "$@" ;;
        zypper) run "${SUDO[@]}" zypper --non-interactive install "$@" ;;
        apk) run "${SUDO[@]}" apk add --no-cache "$@" ;;
        brew) local package; for package in "$@"; do
                  if ! brew list --versions "$package" >/dev/null 2>&1; then run brew install "$package" || return; fi
              done ;;
        *) echo "Unsupported package manager: $PM" >&2; return 1 ;;
    esac
}
upgrade_packages() {
    case "$PM" in
        apt) run "${SUDO[@]}" apt-get upgrade -y ;;
        dnf) run "${SUDO[@]}" dnf upgrade -y ;;
        pacman) run "${SUDO[@]}" pacman -Syu --noconfirm ;;
        zypper) run "${SUDO[@]}" zypper --non-interactive update ;;
        apk) run "${SUDO[@]}" apk upgrade ;;
        brew) run brew upgrade ;;
    esac
}
