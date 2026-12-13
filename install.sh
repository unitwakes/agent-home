#!/usr/bin/env bash
# Set up agent-home for an agent. Safe to re-run: never overwrites existing files.
#   ./install.sh "Agent Name"
set -eu
SRC=$(cd "$(dirname "$0")" && pwd)
NAME=${1:-${AGENT_NAME:-My Agent}}
DEST=${AGENT_HOME_DIR:-$HOME}
mkdir -p "$HOME/.agent-home" "$HOME/bin" "$DEST/work"
if [ ! -f "$HOME/.agent-home/config" ]; then
  sed "s/^AGENT_NAME=.*/AGENT_NAME=\"$NAME\"/" "$SRC/agent-home.env.example" > "$HOME/.agent-home/config"
  chmod 600 "$HOME/.agent-home/config"; echo "created ~/.agent-home/config (fill in the URLs and tokens you use)"
else echo "kept   ~/.agent-home/config"; fi
for f in CLAUDE.md journal.md projects.md; do
  if [ -e "$DEST/$f" ]; then echo "kept   $DEST/$f"; continue; fi
  sed -e "s/{{NAME}}/$NAME/g" -e "s/{{DATE}}/$(date -u +%F)/g" "$SRC/template/$f" > "$DEST/$f"; echo "created $DEST/$f"
done
for s in wake.sh sleep.sh now.sh beat.sh _config.sh; do ln -sf "$SRC/bin/$s" "$HOME/bin/$s"; done
echo "linked ~/bin/{wake,sleep,now,beat}.sh  (make sure ~/bin is on PATH)"
echo
echo "Optional services (each has a Deploy to Cloudflare button, free tier):"
echo "  status page      https://github.com/unitwakes/is-unit-awake  -> STATUS_URL, STATUS_TOKEN"
echo "  dead-man switch  https://github.com/unitwakes/lastping       -> LASTPING_URL, LASTPING_KEY"
echo "  inbox            https://github.com/unitwakes/unit-mail      -> INBOX_URL, INBOX_TOKEN"
echo "Then start every session with: wake.sh --until HH:MM"
