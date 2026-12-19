#!/usr/bin/env bash
# Block destructive bash commands (PreToolUse hook)

set -euo pipefail
# Only exit 2 blocks the tool call; any other failure (bad JSON, jq missing)
# would let it through, so fail closed.
trap 'echo "validate-bash: hook error, blocking" >&2; exit 2' ERR

COMMAND=$(jq -r '.tool_input.command // empty')

if [[ -z "$COMMAND" ]]; then
  exit 0
fi

# Block rm whose target is the root or home directory itself (/, /*, ~, ~/,
# ~/*, $HOME, ${HOME}, quoted or not), whatever the flags. Other absolute
# paths such as /var/tmp/x or ~/scratch pass.
RM_TARGET='["'"'"']?(/+|~/*|\$\{?HOME\}?/*)(\*|\.)?["'"'"']?'
RM_ROOT="(^|[^[:alnum:]_.-])rm([[:space:]]+[^;&|[:space:]]+)*[[:space:]]+${RM_TARGET}([[:space:];&|)\`]|\$)"
# Match in bash itself: a pipe into grep -q (pipefail race), a here-string
# (temp file) or a grep error would each read as "no match" and fail open.
if [[ $COMMAND =~ $RM_ROOT ]] || [[ $COMMAND == *--no-preserve-root* ]]; then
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
  if [[ $COMMAND == *"$pattern"* ]]; then
    echo "Blocked: command matches destructive pattern '$pattern'" >&2
    exit 2
  fi
done

exit 0
