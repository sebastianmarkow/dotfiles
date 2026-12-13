#!/bin/bash
# Lock the Bitwarden CLI (vault.markow.io), remove the session key from the
# Keychain (bw-session-sebastian) and remove the one-shot launchd job that
# bw-unlock (fish) scheduled. Run by that job at the deadline, or by bw-lock.
export PATH=/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin
unset BITWARDENCLI_APPDATA_DIR
LABEL=local.claude.bw-autolock
S="$(security find-generic-password -s bw-session-sebastian -w 2>/dev/null)"
if [ -n "$S" ]; then BW_SESSION="$S" bw lock >/dev/null 2>&1; fi
bw lock >/dev/null 2>&1
security delete-generic-password -s bw-session-sebastian >/dev/null 2>&1
mkdir -p "$HOME/Library/Logs"
echo "$(date '+%F %T') bw locked, session item removed, status: $(bw status 2>/dev/null | /usr/bin/python3 -c 'import sys,json;print(json.load(sys.stdin)["status"])' 2>/dev/null)" >> "$HOME/Library/Logs/bw-autolock.log"
rm -f "$HOME/Library/LaunchAgents/$LABEL.plist"
launchctl bootout "gui/$(id -u)/$LABEL" 2>/dev/null
exit 0
