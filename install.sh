#!/usr/bin/env bash
# Install + enable every plugin listed in plugins.json on this Omarchy machine.
# Idempotent: plugins already installed are only enabled if they are disabled.
set -euo pipefail

cd "$(dirname "$0")"

command -v omarchy >/dev/null || { echo "error: omarchy CLI not found on PATH" >&2; exit 1; }

rows=$(python3 - <<'PY'
import json
for p in json.load(open("plugins.json"))["plugins"]:
    print("\t".join([p["id"], p["url"], p["placement"], ",".join(p["kinds"]), p["ref"]]))
PY
)

rc=0
while IFS=$'\t' read -r id url placement kinds ref; do
  installed=$(omarchy plugin list --json | python3 -c '
import json,sys
want=sys.argv[1]
for p in json.load(sys.stdin):
    if p["id"]==want:
        print("enabled" if p["enabled"] else "disabled")
        break
else:
    print("absent")
' "$id")

  case "$installed" in
    absent)
      echo "==> installing $id from $url"
      omarchy plugin add "$url" --yes || { rc=1; continue; }
      installed=disabled
      ;;
    enabled)
      echo "==> $id already installed and enabled"
      continue
      ;;
  esac

  if [[ ",$kinds," == *",bar,"* || $placement == bar ]]; then
    echo "==> enabling $id (bar replacement)"
    omarchy plugin enable "$id" || rc=1
  else
    echo "==> enabling $id --section ${placement:-centerEnd}"
    omarchy plugin enable "$id" --section "${placement:-centerEnd}" || rc=1
  fi

  git -C "$HOME/.config/omarchy/plugins/$id" rev-parse --short HEAD >/dev/null 2>&1 &&
    echo "    installed ref $(git -C "$HOME/.config/omarchy/plugins/$id" rev-parse --short HEAD) (manifest pin ${ref:0:7})" || true
done <<< "$rows"

echo
./verify.sh || rc=$?
exit "$rc"
