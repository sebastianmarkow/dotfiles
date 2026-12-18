#!/usr/bin/env bash
# Block destructive bash commands (PreToolUse hook)

set -euo pipefail

COMMAND=$(jq -r '.tool_input.command // empty')

if [[ -z "$COMMAND" ]]; then
  exit 0
fi

# Block rm whose target is the root or home directory itself (/, /*, ~, ~/,
# ~/*, $HOME, ${HOME}, quoted or not), whatever the flags. Other absolute
# paths such as /var/tmp/x or ~/scratch pass.
RM_TARGET='["'"'"']?(/+|~/*|\$\{?HOME\}?/*)(\*|\.)?["'"'"']?'
RM_ROOT="(^|[^[:alnum:]_.-])rm([[:space:]]+[^;&|[:space:]]+)*[[:space:]]+${RM_TARGET}([[:space:];&|)\`]|\$)"
# Here-strings, not pipes: with pipefail, `printf | grep -q` can report a
# match as a failure when grep exits early, and the guard would fail open.
if grep -qE -- "$RM_ROOT" <<<"$COMMAND" \
  || grep -qF -- '--no-preserve-root' <<<"$COMMAND"; then
  echo "Blocked: rm targets the root or home directory" >&2
  exit 2
fi

# Block irreversible destructive patterns
BLOCKED_PATTERNS=(
  'git push --force'
  'git push -f'
  'git reset --hard'
  'DROP TABLE'
  'DROP DATABASE'
  'truncate /'
  '> /dev/'
)

for pattern in "${BLOCKED_PATTERNS[@]}"; do
  if grep -qF -- "$pattern" <<<"$COMMAND"; then
    echo "Blocked: command matches destructive pattern '$pattern'" >&2
    exit 2
  fi
done

exit 0
