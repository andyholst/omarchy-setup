# omarchy-setup

Personal [Omarchy](https://omarchy.org/) shell-plugin setup for @andyholst — the community
plugins enabled on my main laptop, so a second machine can be brought to the same state.

Only **community plugins that are installed and enabled right now** are listed. Stock
Omarchy plugins, bar layout/ordering, themes, and Hyprland config are deliberately out of
scope; this repo recreates the plugin set, nothing else.

Snapshot: Omarchy `4.6.1-1`, bar `yakumy.station`, 15 plugins, generated `2026-12-11T07:58:15Z`.

## Plugins

| id | name | bar section | kinds | source |
|----|------|-------------|-------|--------|
| `yakumy.station` | Station | bar | bar, bar-widget, service | [Yakumy/Station](https://github.com/Yakumy/Station.git) |
| `dizziee.system-updates` | System Updates | centerEnd | bar-widget | [JJDizz1L/dizziee.system-updates](https://github.com/JJDizz1L/dizziee.system-updates.git) |
| `io.github.i12bp8.netneighbors` | NetNeighbors | centerEnd | bar-widget | [i12bp8/omarchy-netneighbours](https://github.com/i12bp8/omarchy-netneighbours.git) |
| `io.github.twiking.omacontrol` | OmaControl | centerEnd | bar-widget, service | [twiking/omacontrol](https://github.com/twiking/omacontrol.git) |
| `luca.obsidian-daily` | Obsidian Daily | centerEnd | bar-widget | [LucaNerlich/obsidian-daily-qs](https://github.com/LucaNerlich/obsidian-daily-qs.git) |
| `ozdil.security-sentinel` | Security Sentinel | centerEnd | bar-widget | [ozdil/omarchy-security-sentinel](https://github.com/ozdil/omarchy-security-sentinel.git) |
| `techywilbur.pomodoro` | Pomodoro | centerEnd | service, bar-widget | [techywilbur/omarchy-pomodoro](https://github.com/techywilbur/omarchy-pomodoro.git) |
| `touchtype` | Touch Typing Trainer | centerEnd | overlay, bar-widget | [toha82-tech/touchtype](https://github.com/toha82-tech/touchtype.git) |
| `ucmz851.omascan` | OmaScan | centerEnd | bar-widget | [ucmz851/omascan](https://github.com/ucmz851/omascan.git) |
| `ucmz851.omasecurity` | OmaSecurity | centerEnd | bar-widget | [ucmz851/omasecurity](https://github.com/ucmz851/omasecurity.git) |
| `jankeesvw.notification-center` | Notification Center | left | service, bar-widget | [jankeesvw/omarchy-notification-center](https://github.com/jankeesvw/omarchy-notification-center.git) |
| `ssupt.audio-control` | Advanced Audio Control | left | bar-widget, panel | [ssupt/omarchy-audio-control](https://github.com/ssupt/omarchy-audio-control.git) |
| `agx.screen-time` | Screen Time | right | service, bar-widget | [ax1g/quickshell-screentime-plugin](https://github.com/ax1g/quickshell-screentime-plugin.git) |
| `io.github.juancasanueva.plugin-manager` | Plugin Manager | right | bar-widget, panel | [juancasanueva/omarchy-plugin-manager](https://github.com/juancasanueva/omarchy-plugin-manager.git) |
| `sero.local-ai` | Local AI | right | bar-widget | [0xSero/omarchy-local-ai](https://github.com/0xSero/omarchy-local-ai.git) |

## Install on another laptop

```bash
git clone https://github.com/andyholst/omarchy-setup.git
cd omarchy-setup
./install.sh
```

`install.sh` is idempotent. For each manifest entry it runs
`omarchy plugin add <url> --yes` when the plugin is absent, then
`omarchy plugin enable <id> --section <section>` when it is not already enabled. Plugins
that are installed and enabled are left untouched. It finishes by running `verify.sh`.

Plugins are installed from each project's own git origin — never copied as files — so the
code that lands on the target machine is exactly what upstream publishes. `plugins.json`
records the commit each plugin was at when the snapshot was taken; it is a pin for
reference, not something install.sh enforces (upstream may have moved on, and a plugin
pinned by hand is skipped by `omarchy plugin update`).

## Verify

```bash
./verify.sh
```

Exits 0 when every plugin in `plugins.json` is installed and enabled and no enabled
community plugin is missing from the manifest, 1 otherwise.

## Refresh the snapshot

On the machine whose setup you want to capture:

```bash
./tools/generate-manifest.py   # rewrites plugins.json from live state
./verify.sh
git commit -am "snapshot: refresh plugin manifest"
```

## Notes

- Plugins are unsandboxed code inside the long-lived `omarchy-shell` process. Review a
  plugin before enabling it; every manifest entry ships its upstream URL.
- Per-widget settings (`cities`, clock `format`, `vaultPath`, bar ordering, …) live in
  `~/.config/omarchy/shell.json`, not in the plugin repos. Copy that file if you want the
  exact bar arrangement too.
- If you want the whole desktop synced automatically between laptops (themes, shell.json,
  Hyprland, and community plugins reinstalled from git), the marketplace plugin
  [Omasync](https://omarchyplugins.com/plugin.html?id=io.github.dupontbertrand.omasync)
  does that over a paired SSH link. This repo is the manual, reviewable alternative.
