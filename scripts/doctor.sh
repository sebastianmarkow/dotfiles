#!/usr/bin/env bash
# shellcheck disable=SC2088 # "~/..." strings are labels for humans, not paths
# make doctor: read-only report on this machine — are the dotfile links in
# place, and how far do the installed Homebrew packages drift from the
# Brewfiles. Changes nothing. FILES and CONFIGS come from the Makefile.
set -o pipefail
: "${FILES:?run via make doctor}" "${CONFIGS:?run via make doctor}"
cd "$(dirname "$0")/.." || exit 1
repo=$(pwd)
config=${XDG_CONFIG_HOME:-$HOME/.config}

# status PATH WANT: one word on how PATH relates to the repo entry WANT
status() {
    if [ -L "$1" ]; then
        if [ "$(readlink "$1")" != "$2" ]; then
            echo "points elsewhere: $(readlink "$1")"
        elif [ -e "$1" ]; then
            echo ok
        else
            echo "dangling"
        fi
    elif [ -e "$1" ]; then
        echo "real file, not linked"
    else
        echo missing
    fi
}

echo "Links"
for f in $FILES; do printf '  %-28s %s\n' "~/.$f" "$(status "$HOME/.$f" "$repo/$f")"; done
for c in $CONFIGS; do printf '  %-28s %s\n' "~/.config/$c" "$(status "$config/$c" "$repo/$c")"; done

# Links into this repo that the Makefile no longer manages (left over from
# removed entries).
stray=""
# stray_in DIR PREFIX MANAGED: links DIR/PREFIX* into the repo whose name is not in MANAGED
stray_in() {
    local l name
    for l in "$1"/"$2"*; do
        [ -L "$l" ] || continue
        case "$(readlink "$l")" in "$repo"/*) ;; *) continue ;; esac
        name=${l#"$1/$2"}
        case " $3 " in *" $name "*) continue ;; esac
        stray+="  $l -> $(readlink "$l")"$'\n'
    done
}
stray_in "$HOME" . "$FILES"
stray_in "$config" "" "$CONFIGS"
if [ -n "$stray" ]; then printf '\nStray links (not in the Makefile)\n%s' "$stray"; fi

shopt -s nullglob
brewfiles=(install/*.Brewfile)
if [ ${#brewfiles[@]} -gt 0 ] && command -v brew >/dev/null; then
    echo
    echo "Brewfiles (missing entries per group)"
    for b in "${brewfiles[@]}"; do
        group=$(basename "$b" .Brewfile)
        missing=$(brew bundle check --no-upgrade --verbose --file="$b" 2>&1 | sed -n 's/^→ //p' | sed 's/ needs to be installed.*//; s/ is not installed.*//')
        if [ -z "$missing" ]; then
            printf '  %-8s complete\n' "$group"
        else
            printf '  %-8s %s missing: %s\n' "$group" "$(printf '%s\n' "$missing" | wc -l | tr -d ' ')" "$(printf '%s' "$missing" | tr '\n' ',' | sed 's/,/, /g')"
        fi
    done

    echo
    echo "Installed but in no Brewfile (brew bundle cleanup, dry run)"
    all=$(mktemp)
    cat "${brewfiles[@]}" >"$all"
    # Without --force, cleanup asks before uninstalling when stdin and stdout are
    # a terminal; with stdin closed it only lists what it would remove.
    brew bundle cleanup --file="$all" </dev/null 2>&1 | sed 's/^/  /'
    rm -f "$all"
fi
exit 0
