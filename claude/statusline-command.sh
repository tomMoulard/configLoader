#!/usr/bin/env bash
# Claude Code statusLine command
# Shows: cyan model name + context usage + account rate-limit usage (when available)
# + the pull requests this session touched, as clickable (#N) links.

input=$(cat)

PURPLE=$(tput setaf 5 2>/dev/null || printf '\033[1;35m')
CYAN=$(tput setaf 6 2>/dev/null || printf '\033[1;36m')
COLOR_OFF=$(tput sgr0 2>/dev/null || printf '\033[0m')

model=$(echo "$input" | jq -r '.model.display_name // ""')

used=$(echo "$input" | jq -r '.context_window.used_percentage // empty')
if [ -n "$used" ]; then
    ctx_str=$(printf " ctx:%.0f%%" "$used")
else
    ctx_str=""
fi

five=$(echo "$input" | jq -r '.rate_limits.five_hour.used_percentage // empty')
week=$(echo "$input" | jq -r '.rate_limits.seven_day.used_percentage // empty')
rate_str=""
if [ -n "$five" ] || [ -n "$week" ]; then
    rate_str=" ${PURPLE}|${COLOR_OFF}${CYAN}"
    [ -n "$five" ] && rate_str="${rate_str} 5h:$(printf '%.0f' "$five")%"
    [ -n "$week" ] && rate_str="${rate_str} wk:$(printf '%.0f' "$week")%"
fi

# Pull requests touched by this session: the pr-link entries Claude Code
# records, plus every PR URL or GitHub MCP pull_number in a tool call input.
pr_str=""
transcript=$(echo "$input" | jq -r '.transcript_path // empty')
if [ -n "$transcript" ] && [ -f "$transcript" ]; then
    prs=$(grep -E '"type":"pr-link"|github\.com/[^/"]+/[^/"]+/pull/[0-9]+|"pull_number"' "$transcript" 2>/dev/null |
        jq -r '
            if .type == "pr-link" then .prUrl
            elif .type == "assistant" then
                (.message.content // [])[]? | select(.type == "tool_use") | .input |
                ( (tostring | scan("https://github\\.com/[^/\"\\s]+/[^/\"\\s]+/pull/[0-9]+")),
                  (select(.owner? and .repo? and .pull_number?) |
                      "https://github.com/\(.owner)/\(.repo)/pull/\(.pull_number)") )
            else empty end' 2>/dev/null |
        awk '!seen[tolower($0)]++')
    # Prefix each PR with its repository name when the PRs span several
    # repositories, so (#2553) reads as (orchestrator#2553).
    repo_count=$(printf '%s\n' "$prs" | awk -F/ 'NF { print tolower($5) }' | sort -u | wc -l)
    ESC=$(printf '\033')
    for url in $prs; do
        num=${url##*/}
        label="#${num}"
        if [ "$repo_count" -gt 1 ]; then
            repo=${url%/pull/*}
            label="${repo##*/}#${num}"
        fi
        pr_str="${pr_str} ${ESC}]8;;${url}${ESC}\\(${label})${ESC}]8;;${ESC}\\"
    done
    [ -n "$pr_str" ] && pr_str=" ${PURPLE}|${COLOR_OFF}${CYAN}${pr_str}"
fi

printf "%s%s%s%s%s%s\n" \
    "$CYAN" "$model" "$ctx_str" "$rate_str" "$pr_str" "$COLOR_OFF"
