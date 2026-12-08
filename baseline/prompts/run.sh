#!/usr/bin/env bash
# run.sh NAME BRIEF "VARIANT" — one Codex image generation outside the dispatcher.
set -uo pipefail
B="$(cd "$(dirname "$0")" && pwd)"
NAME="$1"; BRIEF="$2"; VARIANT="$3"
PROMPT="$(sed -e "s|{BRIEF}|$BRIEF|g" -e "s|{NAME}|$NAME|g" -e "s|{VARIANT}|$VARIANT|g" "$B/task.md")"
cd "$B"
~/.local/bin/codex exec --skip-git-repo-check -C "$B" -s workspace-write \
  -i refs/dry-ford.png -i refs/marked.png -i refs/scree-lurker.png -i refs/varen.png ${EXTRA:+-i $EXTRA} \
  -o "$B/out/$NAME.last.txt" "$PROMPT" > "$B/out/$NAME.log" 2>&1 < /dev/null
echo "exit=$? $NAME"
