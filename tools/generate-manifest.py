#!/usr/bin/env python3
"""Regenerate plugins.json from the running Omarchy machine.

Only community (non first-party) shell plugins that are currently enabled are
recorded — plugins installed but disabled stay out, so the manifest describes
exactly the setup in use.

Run: ./tools/generate-manifest.py
"""
import json
import subprocess
import sys
from datetime import datetime, timezone
from pathlib import Path

HOME = Path.home()
SHELL_JSON = HOME / ".config/omarchy/shell.json"
PLUGINS_DIR = HOME / ".config/omarchy/plugins"
OUT = Path(__file__).resolve().parent.parent / "plugins.json"


def run(cmd):
    return subprocess.run(cmd, capture_output=True, text=True, check=True).stdout.strip()


def main():
    catalog = json.loads(run(["omarchy", "plugin", "list", "--json"]))
    shell = json.loads(SHELL_JSON.read_text()) if SHELL_JSON.exists() else {}
    layout = (shell.get("bar") or {}).get("layout") or {}

    section_of = {}
    for section, widgets in layout.items():
        for widget in widgets or []:
            section_of.setdefault(widget.get("id"), section)

    bar_id = (shell.get("bar") or {}).get("id")
    plugins = []
    for plugin in catalog:
        if plugin["firstParty"] or not plugin["enabled"]:
            continue
        pid = plugin["id"]
        directory = PLUGINS_DIR / pid
        url = run(["git", "-C", str(directory), "remote", "get-url", "origin"])
        ref = run(["git", "-C", str(directory), "rev-parse", "HEAD"])
        dirty = bool(run(["git", "-C", str(directory), "status", "--porcelain"]))
        kinds = plugin["kinds"]
        plugins.append({
            "id": pid,
            "name": plugin["name"],
            "url": url,
            "ref": ref,
            "kinds": kinds,
            "placement": "bar" if "bar" in kinds and pid == bar_id else section_of.get(pid, ""),
            "dirty": dirty,
        })

    order = {"bar": 0, "center": 1, "centerBegin": 2, "centerEnd": 3, "left": 4, "tray": 5, "right": 6}
    plugins.sort(key=lambda p: (order.get(p["placement"], 9), p["id"]))

    manifest = {
        "generated": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "host": run(["hostname"]),
        "omarchy_version": run(["omarchy", "version"]).splitlines()[0],
        "bar": bar_id,
        "plugins": plugins,
    }
    OUT.write_text(json.dumps(manifest, indent=2) + "\n")
    print(f"wrote {OUT} ({len(plugins)} plugins)")


if __name__ == "__main__":
    sys.exit(main())
