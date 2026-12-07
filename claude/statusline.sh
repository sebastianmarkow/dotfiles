#!/usr/bin/env bash
# Claude Code status line: model · context · 5h / 7d rate-limit usage bars.
# Reads the statusLine JSON on stdin (https://code.claude.com/docs/en/statusline).
# rate_limits only exists for Pro/Max subscribers and after the first API response;
# each window may be absent independently, so every segment is optional.

input=$(cat)

# Unit separator, not tab: tab is IFS whitespace, so empty fields would collapse.
IFS=$'\x1f' read -r model ctx h5 h5_reset d7 d7_reset < <(
  jq -r '[
      (.model.display_name // "?"),
      (.context_window.used_percentage // "" | tostring),
      (.rate_limits.five_hour.used_percentage // "" | tostring),
      (.rate_limits.five_hour.resets_at // "" | tostring),
      (.rate_limits.seven_day.used_percentage // "" | tostring),
      (.rate_limits.seven_day.resets_at // "" | tostring)
    ] | join("\u001f")' <<<"$input"
)

dim=$'\e[2m' reset=$'\e[0m'

color() { # pct -> ANSI color
  local p=${1%.*}
  if ((p >= 90)); then printf '\e[31m'
  elif ((p >= 70)); then printf '\e[33m'
  else printf '\e[32m'; fi
}

bar() { # pct width -> ▰▰▰▱▱
  local p=${1%.*} w=$2 filled i out=""
  filled=$(((p * w + 50) / 100))
  ((filled > w)) && filled=$w
  for ((i = 0; i < w; i++)); do
    ((i < filled)) && out+="▰" || out+="▱"
  done
  printf '%s' "$out"
}

until_reset() { # epoch -> "2h13m" / "3d4h"
  local s=$(($1 - $(date +%s)))
  ((s < 0)) && s=0
  if ((s >= 86400)); then printf '%dd%dh' $((s / 86400)) $((s % 86400 / 3600))
  elif ((s >= 3600)); then printf '%dh%02dm' $((s / 3600)) $((s % 3600 / 60))
  else printf '%dm' $((s / 60)); fi
}

segment() { # label pct reset
  local label=$1 p=$2 r=$3
  [[ -z $p ]] && return
  printf ' %s│%s %s %s%s %d%%%s' "$dim" "$reset" "$label" "$(color "$p")" "$(bar "$p" 10)" "${p%.*}" "$reset"
  [[ -n $r ]] && printf ' %s↻%s%s' "$dim" "$(until_reset "${r%.*}")" "$reset"
}

out="$model"
[[ -n $ctx ]] && out+=" ${dim}│${reset} ctx $(color "$ctx")${ctx%.*}%${reset}"
out+=$(segment 5h "$h5" "$h5_reset")
out+=$(segment 7d "$d7" "$d7_reset")
printf '%s\n' "$out"
