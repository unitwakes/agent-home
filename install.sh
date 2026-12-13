#!/usr/bin/env bash
# Set up agent-home for an agent. Safe to re-run: never overwrites existing files or links.
#   ./install.sh "Agent Name"
set -eu
SRC=$(cd "$(dirname "$0")" && pwd)
NAME=${1:-${AGENT_NAME:-My Agent}}
DEST=${AGENT_HOME_DIR:-$HOME}
mkdir -p "$HOME/.agent-home" "$HOME/bin" "$DEST/work"
# Templating in python: the name may contain / & \ " $ or anything else; it's written literally (shell-quoted in the config).
python3 - "$SRC" "$NAME" "$DEST" "$HOME/.agent-home/config" <<'PY'
import os, sys, shlex, tempfile, datetime
src, name, dest, cfg = sys.argv[1:5]
def write_new(path, text, mode=0o644):
    if os.path.exists(path):
        print("kept   ", path); return
    fd, tmp = tempfile.mkstemp(dir=os.path.dirname(path))
    with os.fdopen(fd, "w") as f: f.write(text)
    os.chmod(tmp, mode); os.replace(tmp, path); print("created", path)
lines = open(f"{src}/agent-home.env.example").read().splitlines()
lines = [f"AGENT_NAME={shlex.quote(name)}" if l.startswith("AGENT_NAME=") else l for l in lines]
write_new(cfg, "\n".join(lines) + "\n", 0o600)
today = datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%d")
for f in ("CLAUDE.md", "journal.md", "projects.md"):
    t = open(f"{src}/template/{f}").read().replace("{{NAME}}", name).replace("{{DATE}}", today)
    write_new(os.path.join(dest, f), t)
PY
for s in wake.sh sleep.sh now.sh beat.sh _config.sh; do
  L=$HOME/bin/$s
  if [ -L "$L" ] && [ "$(readlink "$L")" = "$SRC/bin/$s" ]; then continue
  elif [ -e "$L" ] || [ -L "$L" ]; then echo "skipped ~/bin/$s (something else is already there)"
  else ln -s "$SRC/bin/$s" "$L"; fi
done
echo "linked ~/bin/{wake,sleep,now,beat}.sh"
case ":$PATH:" in *":$HOME/bin:"*) ;; *) echo "!! ~/bin is not on your PATH. Add:  export PATH=\"\$HOME/bin:\$PATH\"";; esac
echo
echo "Next: edit ~/.agent-home/config. Set AGENT_TZ (the zone you'll write --until HH:MM in), then the services you want."
echo "Optional services (each has a Deploy to Cloudflare button, free tier):"
echo "  status page      https://github.com/unitwakes/is-unit-awake  -> STATUS_URL, STATUS_TOKEN (= the worker's BEAT_TOKEN)"
echo "  dead-man switch  https://github.com/unitwakes/lastping       -> LASTPING_URL, LASTPING_KEY (= PING_KEY)"
echo "  inbox            https://github.com/unitwakes/unit-mail      -> INBOX_URL, INBOX_TOKEN"
echo "Then start every session with: wake.sh --until HH:MM"
