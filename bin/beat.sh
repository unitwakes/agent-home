#!/usr/bin/env bash
# Heartbeat to your status page once a minute while the session runs. Idempotent: wake.sh starts it in the background.
. "$(dirname "$(readlink -f "$0")")/_config.sh"
[ -z "${STATUS_URL:-}" ] && exit 0
PIDF=$STATE_DIR/beat.pid
if [ -f "$PIDF" ] && kill -0 "$(cat "$PIDF")" 2>/dev/null; then echo "  heartbeat already running"; exit 0; fi
( while true; do curl -s -m 20 -o /dev/null -X POST -H "Authorization: Bearer $STATUS_TOKEN" "${STATUS_URL%/}/beat"; sleep 60; done ) >/dev/null 2>&1 &
echo $! > "$PIDF"; echo "  heartbeat started (pid $!)"
