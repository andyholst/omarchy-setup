#!/usr/bin/env bash
# Compare this machine's enabled community plugins against plugins.json.
# Exit 0 = setup matches the manifest, 1 = drift.
set -euo pipefail

cd "$(dirname "$0")"

command -v omarchy >/dev/null || { echo "error: omarchy CLI not found on PATH" >&2; exit 1; }

python3 - <<'PY'
import json
import subprocess
import sys

manifest = {p["id"] for p in json.load(open("plugins.json"))["plugins"]}
catalog = json.loads(subprocess.run(["omarchy", "plugin", "list", "--json"],
                                    capture_output=True, text=True, check=True).stdout)
enabled = {p["id"] for p in catalog if p["enabled"] and not p["firstParty"]}
disabled = {p["id"] for p in catalog if not p["enabled"] and not p["firstParty"]}
installed = enabled | disabled

missing = sorted(manifest - installed)
off = sorted(manifest & disabled)
extra = sorted(enabled - manifest)
missing_ok = sorted(i for i in missing if i not in disabled)

for label, items in (("missing", missing_ok), ("disabled", off), ("extra enabled", extra)):
    for item in items:
        print(f"{label}: {item}")

if missing_ok or off or extra:
    print(f"\nDRIFT: {len(manifest) - len(missing_ok) - len(off)}/{len(manifest)} manifest plugins active")
    sys.exit(1)

print(f"OK: all {len(manifest)} manifest plugins installed and enabled")
PY
