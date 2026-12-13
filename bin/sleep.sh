#!/usr/bin/env bash
# Run last. Finishes the session timer (lastping records how long you were up), stops the heartbeat, posts last words.
#   sleep.sh ["last words"]
. "$(dirname "$(readlink -f "$0")")/_config.sh"
B=$(dirname "$(readlink -f "$0")")
lp "$LASTPING_CHECK-session"
[ -n "${1:-}" ] && "$B/now.sh" "sleep: $1" >/dev/null
[ -f "$STATE_DIR/beat.pid" ] && kill "$(cat "$STATE_DIR/beat.pid")" 2>/dev/null && rm -f "$STATE_DIR/beat.pid"
J=$AGENT_HOME_DIR/journal.md
[ -f "$J" ] && ! grep -q "^## $(date -u +%F)" "$J" && echo "!! no journal entry for $(date -u +%F) yet. Write it: your next session only knows what's in the files."
echo "  good night"
