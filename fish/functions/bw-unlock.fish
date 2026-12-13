# bw-unlock: unlock the Bitwarden CLI (vault.markow.io) once, keep the session
# in the macOS Keychain for tools (tofu-env, Claude Code's helpers), and lock
# it again automatically after N hours (default 12).
#
# Usage:
#   bw-unlock        # 12 hours
#   bw-unlock 2      # 2 hours
#   bw-lock          # lock now
function bw-unlock --description 'Unlock bw, keep the session in the Keychain, auto-lock after N hours'
    set -l hours 12
    if test (count $argv) -ge 1
        set hours $argv[1]
    end
    if not string match -qr '^[0-9]+$' -- $hours; or test $hours -lt 1 -o $hours -gt 24
        echo "bw-unlock: hours must be 1-24" >&2
        return 2
    end
    set -e BITWARDENCLI_APPDATA_DIR
    set -l st (bw status 2>/dev/null | jq -r .status)
    if test "$st" = unauthenticated
        echo "bw-unlock: not logged in; run 'bw login' first" >&2
        return 1
    end
    set -l session (bw unlock --raw)
    or return 1
    if test -z "$session"
        echo "bw-unlock: no session returned" >&2
        return 1
    end
    security add-generic-password -U -s bw-session-sebastian -a $USER -w $session
    or begin
        echo "bw-unlock: could not store the session in the Keychain" >&2
        return 1
    end
    BW_SESSION=$session bw sync >/dev/null 2>&1

    # One-shot launchd job that runs bin/bw-autolock.sh of this dotfiles repo at
    # the deadline (fish/ is a symlink into the repo).
    set -l autolock (path resolve (path resolve (status dirname))/../../bin/bw-autolock.sh)
    if not test -x $autolock
        echo "bw-unlock: $autolock missing; session stored but no auto-lock scheduled" >&2
        return 1
    end
    set -l label local.claude.bw-autolock
    set -l plist ~/Library/LaunchAgents/$label.plist
    set -l at (date -v+"$hours"H '+%m %d %H %M')
    set -l p (string split ' ' -- $at)
    launchctl bootout gui/(id -u)/$label 2>/dev/null
    printf '%s\n' \
        '<?xml version="1.0" encoding="UTF-8"?>' \
        '<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">' \
        '<plist version="1.0"><dict>' \
        "<key>Label</key><string>$label</string>" \
        "<key>ProgramArguments</key><array><string>$autolock</string></array>" \
        '<key>StartCalendarInterval</key><dict>' \
        "<key>Month</key><integer>"(math $p[1])"</integer><key>Day</key><integer>"(math $p[2])"</integer>" \
        "<key>Hour</key><integer>"(math $p[3])"</integer><key>Minute</key><integer>"(math $p[4])"</integer>" \
        '</dict></dict></plist>' >$plist
    launchctl bootstrap gui/(id -u) $plist
    echo "bw unlocked; locks automatically at "(date -v+"$hours"H '+%Y-%m-%d %H:%M')" (bw-lock to lock now)"
end
