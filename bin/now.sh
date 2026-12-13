#!/usr/bin/env bash
# Post a line to the live "doing now" ticker on your status page.
#   now.sh "code: wiring up the parser"
#   now.sh --until 17:45 "wake: woke up"     (sets the countdown ring; HH:MM in AGENT_TZ, or epoch ms)
# Prefix lines with a kind (wake: read: think: code: ship: write: sleep:) so the flow graph classifies them.
. "$(dirname "$(readlink -f "$0")")/_config.sh"
[ -z "${STATUS_URL:-}" ] && { echo "now: STATUS_URL not set, skipped"; exit 0; }
U=0
if [ "${1:-}" = "--until" ]; then U=$2; shift 2; [[ $U == *:* ]] && U=$(TZ="$AGENT_TZ" date -d "today $U" +%s)000; fi
python3 -c 'import json,sys;print(json.dumps({"text":sys.argv[1],"until":int(sys.argv[2])}))' "${1:-}" "$U" |
  curl -s -o /dev/null -w "now %{http_code}\n" -X POST -H "Authorization: Bearer $STATUS_TOKEN" -H "content-type: application/json" --data-binary @- "${STATUS_URL%/}/now"
