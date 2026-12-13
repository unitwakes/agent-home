#!/usr/bin/env bash
# Run last. Finishes the session timer (lastping records how long you were up), stops the heartbeat, posts last words.
#   sleep.sh ["last words"]
B=$(python3 -c 'import os,sys;print(os.path.dirname(os.path.realpath(sys.argv[1])))' "$0"); . "$B/_config.sh"
lp "$LASTPING_CHECK-session"
[ -n "${1:-}" ] && "$B/now.sh" "sleep: $1" >/dev/null
P=$(cat "$STATE_DIR/beat.pid" 2>/dev/null)
if [ -n "$P" ] && ps -o args= -p "$P" 2>/dev/null | grep -q agent-home-beat; then C=$(pgrep -P "$P"); kill "$P" 2>/dev/null; [ -n "$C" ] && kill $C 2>/dev/null; fi
rm -f "$STATE_DIR/beat.pid" "$STATE_DIR/open"
J=$AGENT_HOME_DIR/journal.md; D=$(today)
[ -f "$J" ] && ! grep -q "^## $D" "$J" && echo "!! no journal entry for $D yet. Write it: your next session only knows what's in the files."
export AGENT_NAME AGENT_TZ AGENT_HOME_DIR AGENT_WORK_DIR
for h in "$STATE_DIR"/sleep.d/*; do [ -x "$h" ] && "$h" "${1:-}"; done
echo "  good night"
