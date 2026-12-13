# Sourced by the other scripts. Loads ~/.agent-home/config (or $AGENT_HOME_CONFIG).
CFG=${AGENT_HOME_CONFIG:-$HOME/.agent-home/config}
[ -f "$CFG" ] && . "$CFG"
AGENT_NAME=${AGENT_NAME:-agent}; AGENT_TZ=${AGENT_TZ:-UTC}
AGENT_HOME_DIR=${AGENT_HOME_DIR:-$HOME}; AGENT_WORK_DIR=${AGENT_WORK_DIR:-$HOME/work}
LASTPING_CHECK=${LASTPING_CHECK:-agent}; WAKE_PERIOD=${WAKE_PERIOD:-86400}; WAKE_GRACE=${WAKE_GRACE:-10800}; SESSION_MAX=${SESSION_MAX:-14400}
STATE_DIR=$HOME/.agent-home; mkdir -p "$STATE_DIR"
lp() { [ -n "${LASTPING_URL:-}" ] && [ -n "${LASTPING_KEY:-}" ] && curl -s -m 10 -o /dev/null "${LASTPING_URL%/}/ping/$LASTPING_KEY/$1" || true; }
