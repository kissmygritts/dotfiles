#!/usr/bin/env bash
input=$(cat)
cwd=$(echo "$input" | jq -r '.workspace.current_dir // .cwd // empty')
[ -z "$cwd" ] && cwd=$(pwd)

# Git info
git_info=""
if git -C "$cwd" rev-parse --git-dir > /dev/null 2>&1; then
  branch=$(git -C "$cwd" symbolic-ref --short HEAD 2>/dev/null || git -C "$cwd" rev-parse --short HEAD 2>/dev/null)
  dirty=""
  if ! git -C "$cwd" diff --quiet 2>/dev/null || ! git -C "$cwd" diff --cached --quiet 2>/dev/null; then
    dirty="*"
  fi
  ahead=$(git -C "$cwd" rev-list --count @{u}..HEAD 2>/dev/null || echo "0")
  behind=$(git -C "$cwd" rev-list --count HEAD..@{u} 2>/dev/null || echo "0")
  arrows=""
  [ "$behind" -gt 0 ] 2>/dev/null && arrows="${arrows}⇣"
  [ "$ahead" -gt 0 ] 2>/dev/null && arrows="${arrows}⇡"
  git_info=" ${branch}${dirty}${arrows}"
fi

# Model
model=$(echo "$input" | jq -r '.model.display_name // empty')

# Context usage
context_used=$(echo "$input" | jq -r '.context_window.used_percentage // empty')
context_str=""
if [ -n "$context_used" ]; then
  context_str=$(printf " ctx:%.0f%%" "$context_used")
fi

# Rate limits
five_pct=$(echo "$input" | jq -r '.rate_limits.five_hour.used_percentage // empty')
week_pct=$(echo "$input" | jq -r '.rate_limits.seven_day.used_percentage // empty')
rate_str=""
if [ -n "$five_pct" ] || [ -n "$week_pct" ]; then
  rate_str=" limits:"
  [ -n "$five_pct" ] && rate_str="${rate_str}5h:$(printf '%.0f' "$five_pct")%"
  [ -n "$five_pct" ] && [ -n "$week_pct" ] && rate_str="${rate_str} "
  [ -n "$week_pct" ] && rate_str="${rate_str}7d:$(printf '%.0f' "$week_pct")%"
fi

printf "\033[34m%s\033[0m\033[38;2;108;108;108m%s\033[0m" "$cwd" "$git_info"
[ -n "$model" ] && printf "\033[38;2;108;108;108m  %s\033[0m" "$model"
[ -n "$context_str" ] && printf "\033[38;2;108;108;108m%s\033[0m" "$context_str"
[ -n "$rate_str" ] && printf "\033[38;2;108;108;108m%s\033[0m" "$rate_str"
