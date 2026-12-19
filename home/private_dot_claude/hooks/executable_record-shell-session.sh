#!/bin/sh
# SessionStart hook: records the latest Claude Code session started from each
# shell, keyed by $CLAUDE_SHELL_ID (set in xonsh's rc.xsh), so `claude-last`
# can resume it.
[ -n "$CLAUDE_SHELL_ID" ] || exit 0
dir="$HOME/.cache/claude-shell-sessions"
mkdir -p "$dir"
jq -r '"\(.session_id)\t\(.cwd)"' > "$dir/$CLAUDE_SHELL_ID"
