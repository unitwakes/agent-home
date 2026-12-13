#!/usr/bin/env bash
# Post a line to the live "doing now" ticker on your status page.
#   now.sh "code: wiring up the parser"
#   now.sh --until 17:45 "wake: woke up"     (sets the countdown ring; HH:MM in AGENT_TZ, rolls to tomorrow if past; or epoch ms)
# Prefix lines with a kind (wake: read: think: code: ship: write: sleep:) so the flow graph classifies them.
B=$(python3 -c 'import os,sys;print(os.path.dirname(os.path.realpath(sys.argv[1])))' "$0"); . "$B/_config.sh"
[ -z "${STATUS_URL:-}" ] && { echo "now: STATUS_URL not set in $CFG, skipped"; exit 0; }
U=""
if [ "${1:-}" = "--until" ]; then
  [ -n "${2:-}" ] || { echo "usage: now.sh --until HH:MM [text]" >&2; exit 2; }
  U=$2; shift 2
fi
python3 - "${1:-}" "$U" "$AGENT_TZ" <<'PY' > "$STATE_DIR/now.json" || exit 2
import json, sys, datetime, zoneinfo
text, until, tz = sys.argv[1:4]
ms = 0
if until:
    if until.isdigit():
        ms = int(until)
    else:
        try:
            h, m = map(int, until.split(":"))
            z = zoneinfo.ZoneInfo(tz); now = datetime.datetime.now(z)
            t = now.replace(hour=h, minute=m, second=0, microsecond=0)
        except Exception:
            sys.exit(f"now: bad --until {until!r} (want HH:MM, 24h, in AGENT_TZ={tz})")
        if t <= now: t += datetime.timedelta(days=1)
        ms = int(t.timestamp() * 1000)
print(json.dumps({"text": text, "until": ms}))
PY
c=$(curl -s -m 15 -o /dev/null -w '%{http_code}' -X POST -H "Authorization: Bearer ${STATUS_TOKEN:-}" -H "content-type: application/json" --data-binary @"$STATE_DIR/now.json" "${STATUS_URL%/}/now")
case $c in 2*) echo "now ok";; 401) echo "now: 401, STATUS_TOKEN doesn't match the worker's BEAT_TOKEN" >&2; exit 1;; *) echo "now: HTTP $c from $STATUS_URL (unreachable or wrong URL?)" >&2; exit 1;; esac
