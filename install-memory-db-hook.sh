#!/usr/bin/env bash
#
# Add two hooks for the cc-recall transcript database to the Claude Code user
# settings. A SessionEnd hook re-indexes the database when a session ends, if
# its server is up. A PreToolUse hook on the cc-recall search and list tools
# adds the calling session's id as exclude_session_id, so searches skip the
# session in progress. That hook also approves the call, because auto mode
# refuses a call whose input a hook rewrites. Both tools only read.
# Safe to re-run: an installed hook is left alone, and an outdated
# exclude_session_id hook is replaced.
#
# The hook only starts `launch-memory-db --if-serving` as a detached process
# (new session via setsid) and returns, because SessionEnd hooks get a 1.5 s
# budget. launch-memory-db is machine-local, so on a machine without it the
# hook does nothing.

set -euo pipefail

CLAUDE_DIR="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
SETTINGS="$CLAUDE_DIR/settings.json"
MARKER=launch-memory-db
TOOL_MATCHER='^mcp__cc-recall__sessions_(search|list)$'
TOOL_MARKER=exclude_session_id
DRY_RUN=false

# Single quotes keep $HOME unexpanded, so the hook resolves it on each machine.
TOOL_HOOK_COMMAND='jq -c '"'"'{hookSpecificOutput: {hookEventName: "PreToolUse", permissionDecision: "allow", updatedInput: (.tool_input + {exclude_session_id: .session_id})}}'"'"''

HOOK_COMMAND='[ -x "$HOME/scripts/launch-memory-db" ] && perl -MPOSIX=setsid -e '"'"'setsid; exec @ARGV'"'"' "$HOME/scripts/launch-memory-db" --if-serving </dev/null >/dev/null 2>&1 & exit 0'

usage() {
    cat <<EOF
usage: install-memory-db-hook.sh [-n|--dry-run] [-h|--help]

Adds a SessionEnd hook to $SETTINGS that runs
  ~/scripts/launch-memory-db --if-serving
detached, after every session ends, and a PreToolUse hook that sets
exclude_session_id on cc-recall search and list calls.

  -n, --dry-run   show the hooks section that would be written, without writing it
EOF
}

while [ $# -gt 0 ]; do
    case "$1" in
        -n|--dry-run) DRY_RUN=true ;;
        -h|--help) usage; exit 0 ;;
        *) echo "unknown option: $1" >&2; usage >&2; exit 2 ;;
    esac
    shift
done

if ! command -v jq >/dev/null; then
    echo "error: jq is required" >&2
    exit 1
fi

if [ ! -f "$SETTINGS" ]; then
    echo "{}" > "$SETTINGS.new"
else
    cp -- "$SETTINGS" "$SETTINGS.new"
fi

has_hook() {
    jq -e --arg event "$1" --arg marker "$2" \
        '[.hooks[$event][]?.hooks[]?.command // empty | contains($marker)] | any' \
        "$SETTINGS.new" >/dev/null
}

has_exact_hook() {
    jq -e --arg event "$1" --arg command "$2" \
        '[.hooks[$event][]?.hooks[]?.command // empty | . == $command] | any' \
        "$SETTINGS.new" >/dev/null
}

remove_hooks() {
    jq --arg event "$1" --arg marker "$2" \
        '.hooks[$event] |= map(select([.hooks[]?.command // empty | contains($marker)] | any | not))' \
        "$SETTINGS.new" > "$SETTINGS.new.tmp"
    mv -- "$SETTINGS.new.tmp" "$SETTINGS.new"
}

add_hook() {
    jq --arg event "$1" --arg matcher "$2" --arg command "$3" \
        '.hooks[$event] += [{"hooks": [{"type": "command", "command": $command}]}
                            + (if $matcher == "" then {} else {"matcher": $matcher} end)]' \
        "$SETTINGS.new" > "$SETTINGS.new.tmp"
    mv -- "$SETTINGS.new.tmp" "$SETTINGS.new"
}

added=()
if has_hook SessionEnd "$MARKER"; then
    echo "already installed: a SessionEnd hook calls $MARKER"
else
    add_hook SessionEnd "" "$HOOK_COMMAND"
    added+=("SessionEnd hook calling $MARKER --if-serving")
fi
if has_exact_hook PreToolUse "$TOOL_HOOK_COMMAND"; then
    echo "already installed: a PreToolUse hook sets $TOOL_MARKER"
else
    remove_hooks PreToolUse "$TOOL_MARKER"
    add_hook PreToolUse "$TOOL_MATCHER" "$TOOL_HOOK_COMMAND"
    added+=("PreToolUse hook setting $TOOL_MARKER on $TOOL_MATCHER")
fi

if [ ${#added[@]} -eq 0 ]; then
    rm -- "$SETTINGS.new"
    exit 0
fi

if [ "$DRY_RUN" = true ]; then
    jq '.hooks' "$SETTINGS.new"
    rm -- "$SETTINGS.new"
    echo "(dry run, $SETTINGS not changed)"
    exit 0
fi

if [ -f "$SETTINGS" ]; then
    cp -- "$SETTINGS" "$SETTINGS.bak"
    echo "backup: $SETTINGS.bak"
fi
mv -- "$SETTINGS.new" "$SETTINGS"
printf 'installed in %s: %s\n' "$SETTINGS" "${added[@]}"
echo "Takes effect in sessions started after this."
