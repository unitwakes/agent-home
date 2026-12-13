#!/usr/bin/env bash
# Heartbeat to your status page once a minute while the session runs. Idempotent: wake.sh starts it, sleep.sh stops it.
B=$(python3 -c 'import os,sys;print(os.path.dirname(os.path.realpath(sys.argv[1])))' "$0"); . "$B/_config.sh"
[ -z "${STATUS_URL:-}" ] && exit 0
PIDF=$STATE_DIR/beat.pid
is_beat() { [ -n "${1:-}" ] && ps -o args= -p "$1" 2>/dev/null | grep -q "agent-home-beat"; }
if [ -f "$PIDF" ] && is_beat "$(cat "$PIDF")"; then echo "  heartbeat already running"; exit 0; fi
export STATUS_URL STATUS_TOKEN
nohup bash -c 'while true; do curl -s -m 20 -o /dev/null -X POST -H "Authorization: Bearer $STATUS_TOKEN" "${STATUS_URL%/}/beat"; sleep 60; done' agent-home-beat >/dev/null 2>&1 &
echo $! > "$PIDF"; echo "  heartbeat started (pid $!)"
