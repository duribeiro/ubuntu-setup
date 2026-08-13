#!/bin/bash
# Optional: installs development languages (Python, Go, Rust) - choose what you want.
# Usage:
#   ./scripts/install-languages.sh              # asks which languages
#   ./scripts/install-languages.sh python       # installs only Python
#   ./scripts/install-languages.sh python rust  # installs Python and Rust
set -e

AVAILABLE_LANGS=("python" "go" "rust")

resolve_names() {
    local input="$1" resolved=""
    case "$input" in
        python|py)   resolved="python" ;;
        go|golang)   resolved="go" ;;
        rust|rustc)  resolved="rust" ;;
    esac
    [ -n "$resolved" ] && echo "$resolved"
}

SELECTED=()
if [ "$#" -gt 0 ]; then
    for arg in "$@"; do
        r=$(resolve_names "$arg")
        if [ -n "$r" ]; then
            SELECTED+=("$r")
        else
            echo "Unknown language: '$arg' (available: python, go, rust)"
        fi
    done
else
    echo "=========================================================="
    echo " Select Development Languages to Install "
    echo "=========================================================="
    echo " 1. Python (pip + venv)"
    echo " 2. Go"
    echo " 3. Rust"
    echo " 0. None / cancel"
    echo "----------------------------------------------------------"
    echo " Enter the numbers you want, separated by spaces (ex: '1 3'):"
    read -r -p "> " -a CHOICES
    for c in "${CHOICES[@]}"; do
        case "$c" in
            1) SELECTED+=("python") ;;
            2) SELECTED+=("go") ;;
            3) SELECTED+=("rust") ;;
            0|"") ;;
            *) echo "Unknown option: $c (ignored)" ;;
        esac
    done
fi

if [ "${#SELECTED[@]}" -eq 0 ]; then
    echo "No languages selected. Nothing to do."
    exit 0
fi

echo ""
echo "=========================================================="
echo " Installing: ${SELECTED[*]}"
echo "=========================================================="

for lang in "${SELECTED[@]}"; do
    case "$lang" in
        python)
            echo "Installing Python (pip + venv)..."
            sudo apt-get update -qq
            sudo apt-get install -y python3 python3-pip python3-venv
            echo "  $(python3 --version)"
            ;;
        go)
            echo "Installing Go..."
            sudo apt-get update -qq
            sudo apt-get install -y golang-go
            echo "  $(go version)"
            ;;
        rust)
            echo "Installing Rust (via rustup)..."
            if command -v cargo >/dev/null 2>&1; then
                echo "  Rust already installed: $(rustc --version)"
            else
                sudo apt-get update -qq
                sudo apt-get install -y rustup
                # Profile minimal avoids interactive prompts; installs stable toolchain
                rustup default stable --profile minimal -y || rustup default stable
                echo "  $(rustc --version)"
            fi
            ;;
    esac
done

echo "=========================================================="
echo " Languages installed successfully!"
echo "=========================================================="
