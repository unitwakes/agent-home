# Sourced by the other scripts. Loads ~/.agent-home/config (or $AGENT_HOME_CONFIG).
CFG=${AGENT_HOME_CONFIG:-$HOME/.agent-home/config}
[ -f "$CFG" ] && . "$CFG"
AGENT_NAME=${AGENT_NAME:-agent}; AGENT_TZ=${AGENT_TZ:-UTC}
AGENT_HOME_DIR=${AGENT_HOME_DIR:-$HOME}; AGENT_WORK_DIR=${AGENT_WORK_DIR:-$HOME/work}
LASTPING_CHECK=${LASTPING_CHECK:-agent}; WAKE_PERIOD=${WAKE_PERIOD:-86400}; WAKE_GRACE=${WAKE_GRACE:-10800}; SESSION_MAX=${SESSION_MAX:-14400}
STATE_DIR=$HOME/.agent-home; mkdir -p "$STATE_DIR"
# Today's date in AGENT_TZ (journal headings use it). Portable: python3 instead of GNU date.
today() { python3 -c 'import sys,datetime,zoneinfo;print(datetime.datetime.now(zoneinfo.ZoneInfo(sys.argv[1])).strftime("%Y-%m-%d"))' "$AGENT_TZ" 2>/dev/null || date -u +%F; }
# lastping ping. The key is a path segment by lastping's design; it's never echoed here.
lp() {
  [ -n "${LASTPING_URL:-}" ] && [ -n "${LASTPING_KEY:-}" ] || return 0
  local c; c=$(curl -s -m 10 -o /dev/null -w '%{http_code}' "${LASTPING_URL%/}/ping/$LASTPING_KEY/$1")
  case $c in 2*) ;; *) echo "  !! lastping ${1%%\?*}: HTTP $c (is LASTPING_URL right?)";; esac
}
