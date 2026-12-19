#!/usr/bin/env bash
# shellcheck disable=SC2088 # "~/..." strings are labels for humans, not paths
# make check: lint and validate the repo, then test `make dotfiles` against a
# throwaway HOME. Prints PASS/FAIL/SKIP per check, exits 1 if any check failed.
# FILES and CONFIGS come from the Makefile.
# bash 3.2 compatible (stock macOS): no mapfile, no set -u with empty arrays
set -o pipefail
: "${FILES:?run via make check}" "${CONFIGS:?run via make check}"
cd "$(dirname "$0")/.." || exit 1
repo=$(pwd)
failed=0

pass() { printf '\033[32mPASS\033[0m %s\n' "$1"; }
skip() { printf '\033[33mSKIP\033[0m %s (%s)\n' "$1" "$2"; }
fail() {
    printf '\033[31mFAIL\033[0m %s\n' "$1"
    if [ -n "${2:-}" ]; then printf '%s\n' "$2" | sed 's/^/     /'; fi
    failed=1
}
has() { command -v "$1" >/dev/null 2>&1; }

# run_quiet NAME CMD...: passes when CMD exits 0 and prints nothing.
run_quiet() {
    local name=$1 out
    shift
    if out=$("$@" 2>&1) && [ -z "$out" ]; then pass "$name"; else fail "$name" "$out"; fi
}

tracked() { git ls-files -- "$@"; }

# --- shell -------------------------------------------------------------------
if has shellcheck; then
    sh_files=()
    while IFS= read -r f; do sh_files+=("$f"); done < <(tracked '*.sh')
    run_quiet "shellcheck (${#sh_files[@]} files)" shellcheck -S warning "${sh_files[@]}"
else
    skip shellcheck "not installed"
fi

# --- fish --------------------------------------------------------------------
if has fish; then
    fish_files=()
    while IFS= read -r f; do fish_files+=("$f"); done < <(tracked '*.fish')
    out=""
    for f in "${fish_files[@]}"; do out+=$(fish --no-execute "$f" 2>&1); done
    if [ -z "$out" ]; then pass "fish syntax (${#fish_files[@]} files)"; else fail "fish syntax" "$out"; fi
    # fisher.fish and completions are vendored or generated
    own_fish=()
    while IFS= read -r f; do own_fish+=("$f"); done < <(tracked 'fish/*.fish' ':!fish/functions/fisher.fish' ':!fish/completions/*')
    run_quiet "fish_indent (${#own_fish[@]} files)" fish_indent --check "${own_fish[@]}"
else
    skip fish "not installed"
fi

# --- tmux --------------------------------------------------------------------
if has tmux; then
    sock="check-$$"
    run_quiet "tmux.conf loads" tmux -L "$sock" -f /dev/null new-session -d \; source-file "$repo/tmux.conf"
    tmux -L "$sock" kill-server >/dev/null 2>&1
else
    skip tmux "not installed"
fi

# --- ghostty -----------------------------------------------------------------
ghostty_bin=$(command -v ghostty || echo /Applications/Ghostty.app/Contents/MacOS/ghostty)
if [ -x "$ghostty_bin" ]; then
    run_quiet "ghostty config valid" "$ghostty_bin" +validate-config --config-file="$repo/ghostty/config.ghostty"
else
    skip ghostty "not installed"
fi

# --- nvim --------------------------------------------------------------------
# Start the real config headless and give async plugin setup a moment to fail.
if has nvim && [ "$(readlink "${XDG_CONFIG_HOME:-$HOME/.config}/nvim")" = "$repo/nvim" ]; then
    out=$(nvim --headless "+lua vim.defer_fn(function() vim.cmd('qa!') end, 1500)" 2>&1)
    errors=$(printf '%s' "$out" | tr '\r' '\n' | sed 's/\[nvim-treesitter/\n&/g' | grep -E 'E[0-9]+:|[Ee]rror' | head -5)
    if [ -z "$errors" ]; then pass "nvim starts cleanly"; else fail "nvim starts cleanly" "$errors"; fi
else
    skip nvim "not installed or ~/.config/nvim is not this repo"
fi

# --- data files --------------------------------------------------------------
if has jq; then
    out=""
    while IFS= read -r f; do jq empty "$f" >/dev/null 2>&1 || out+="$f"$'\n'; done < <(tracked '*.json')
    if [ -z "$out" ]; then pass "JSON parses"; else fail "JSON parses" "$out"; fi
else
    skip JSON "jq not installed"
fi
if has python3 && python3 -I -c 'import tomllib' 2>/dev/null; then
    out=""
    while IFS= read -r f; do
        python3 -I -c 'import sys, tomllib; tomllib.load(open(sys.argv[1], "rb"))' "$f" 2>/dev/null || out+="$f"$'\n'
    done < <(tracked '*.toml')
    if [ -z "$out" ]; then pass "TOML parses"; else fail "TOML parses" "$out"; fi
else
    skip TOML "python3 with tomllib not installed"
fi

# --- Brewfiles ---------------------------------------------------------------
shopt -s nullglob
brewfiles=(install/*.Brewfile)
if [ ${#brewfiles[@]} -eq 0 ]; then
    skip Brewfiles "none yet"
elif has brew; then
    out=""
    for b in "${brewfiles[@]}"; do
        o=$(brew bundle list --all --file="$b" 2>&1 >/dev/null) || out+="$b: $o"$'\n'
    done
    if [ -z "$out" ]; then pass "Brewfiles parse (${#brewfiles[@]})"; else fail "Brewfiles parse" "$out"; fi
    # Third-party items (user/tap/name) must carry `trusted: true`: Homebrew
    # refuses untrusted taps, and `brew bundle list` does not notice.
    untrusted=$(grep -nE '^(brew|cask) "[^"]+/[^"]+/[^"]+"' "${brewfiles[@]}" | grep -v 'trusted: true')
    if [ -z "$untrusted" ]; then pass "third-party Brewfile items trusted"; else fail "third-party Brewfile items trusted" "$untrusted"; fi
    # Every core formula/cask must exist and not be deprecated or disabled.
    # Third-party names are not checked: their taps may not be tapped.
    if has jq; then
        for kind in brew cask; do
            flag=--formula
            [ $kind = cask ] && flag=--cask
            names=$(grep -hE "^$kind \"[^\"/]+\"" "${brewfiles[@]}" | sed -E 's/^[a-z]+ "([^"]+)".*/\1/')
            # shellcheck disable=SC2086 # one argument per name
            if ! json=$(brew info --json=v2 $flag $names 2>/dev/null); then
                fail "Brewfile $kind names exist" "$(brew info --json=v2 $flag $names 2>&1 >/dev/null | grep -i error)"
                continue
            fi
            if ! bad=$(jq -r '(.formulae + .casks)[] | select(.deprecated or .disabled) | "\(.name // .token): \(.disable_reason // .deprecation_reason)"' <<<"$json"); then
                fail "Brewfile $kind names" "could not parse brew info output"
            elif [ -n "$bad" ]; then
                fail "Brewfile $kind names" "$bad"
            else
                pass "Brewfile $kind names exist, none disabled ($(printf '%s\n' "$names" | wc -l | tr -d ' '))"
            fi
        done
    else
        skip "Brewfile names" "jq not installed"
    fi
else
    skip Brewfiles "brew not installed"
fi

# --- Makefile on a fresh Mac -------------------------------------------------
# Recipes must see Homebrew even when the caller's PATH does not have it.
# (captured first: `make -p | grep -q` races under pipefail, SC2337)
db=$(env -i /usr/bin/make -s -C "$repo" -pn help 2>/dev/null)
if [[ $db == *$'\n'"PATH := /opt/homebrew/bin:/opt/homebrew/sbin:"* ]]; then
    pass "make exports the Homebrew PATH (empty environment)"
else
    fail "make exports the Homebrew PATH (empty environment)"
fi

# --- make dotfiles in a sandbox HOME -----------------------------------------
sandbox=$(mktemp -d "${TMPDIR:-/tmp}/dotfiles-check.XXXXXX")
trap 'rm -rf "$sandbox"' EXIT
# Pre-existing real files must be moved aside, not deleted.
mkdir -p "$sandbox/.config/fish"
echo keep >"$sandbox/.config/fish/mine"
echo keep >"$sandbox/.gitconfig"
mk() { make -s -C "$repo" dotfiles HOME="$sandbox" XDG_CONFIG_HOME="$sandbox/.config" XDG_DATA_HOME="$sandbox/.local/share" 2>&1; }

problems=""
out=$(mk) || problems+="make dotfiles failed: $out"$'\n'
for f in $FILES; do
    [ "$(readlink "$sandbox/.$f")" = "$repo/$f" ] && [ -e "$sandbox/.$f" ] || problems+="~/.$f is not a working link to $f"$'\n'
done
for c in $CONFIGS; do
    [ "$(readlink "$sandbox/.config/$c")" = "$repo/$c" ] && [ -e "$sandbox/.config/$c" ] || problems+="~/.config/$c is not a working link to $c"$'\n'
done
for kept in ".config/fish.bak.*/mine" ".gitconfig.bak.*"; do
    # shellcheck disable=SC2206 # glob on purpose
    m=($sandbox/$kept)
    [ ${#m[@]} -eq 1 ] && [ "$(cat "${m[0]}")" = keep ] || problems+="pre-existing ~/$kept was not backed up"$'\n'
done
before=$(find "$sandbox" -maxdepth 2 -name '*.bak.*' | wc -l)
out=$(mk) || problems+="second make dotfiles failed: $out"$'\n'
after=$(find "$sandbox" -maxdepth 2 -name '*.bak.*' | wc -l)
[ "$before" -eq "$after" ] || problems+="second run created new backups ($before → $after)"$'\n'
if [ -z "$problems" ]; then pass "make dotfiles (sandbox, backups, idempotent)"; else fail "make dotfiles (sandbox)" "$problems"; fi

exit "$failed"
