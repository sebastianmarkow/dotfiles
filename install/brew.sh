#!/usr/bin/env bash
# make brew — install Homebrew (Apple Silicon prefix) if missing, then update it.
set -euo pipefail

brew=/opt/homebrew/bin/brew
if [ -x "$brew" ]; then
    echo "Homebrew: $("$brew" --version | head -1)"
else
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
"$brew" update >/dev/null
