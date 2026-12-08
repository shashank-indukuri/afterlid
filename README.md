<p align="center">
  <img src="docs/logo.png" width="128" alt="Afterlid logo: a crescent moon with two stars">
</p>

<h1 align="center">Afterlid</h1>

<p align="center"><b>Close the lid. Your agents keep working.</b></p>

<p align="center">
  <img alt="macOS 14+" src="https://img.shields.io/badge/macOS-14%2B-black">
  <img alt="Swift 6.4" src="https://img.shields.io/badge/Swift-6.4-orange">
  <img alt="MIT license" src="https://img.shields.io/badge/license-MIT-blue">
</p>

Afterlid is a free menu bar app that keeps a MacBook awake with the lid closed, on battery, with no external display. Claude Code, Codex, Kiro, Cursor, builds and downloads keep running, and you can still reach the Mac over SSH or Screen Sharing. When the work is done, the battery runs low or the Mac gets hot, Afterlid lets it sleep.

<!-- Demo GIF: close the lid, an agent keeps running, open it and the job is done. -->

## Install

1. Download `Afterlid-<version>.zip` from [Releases](https://github.com/shashank-indukuri/afterlid/releases), unzip it and move `Afterlid.app` to Applications.
2. Open it. Afterlid is not notarized, so macOS blocks the first launch. Open **System Settings > Privacy & Security** and click **Open Anyway**.
3. Click the moon in the menu bar and choose **Enable Lid-Closed Mode…**. macOS asks for your password once. See [Why it needs your password](#why-it-needs-your-password).
4. Optional: turn on **Open at Login**. After installing a new version, turn it off and on once so macOS picks up the new copy.

## Use

![Menu bar icons: sleeping moon, filled moon, moon with stars](docs/icon-states.png)

| Icon | Meaning |
|---|---|
| Sleeping moon | Off. The Mac sleeps normally. |
| Filled moon | While agents work is on, and no agent is busy yet. |
| Moon with stars | Keeping the Mac awake. |

| Mode | What it does |
|---|---|
| Off | The Mac sleeps normally. Afterlid starts in this mode. |
| Always | Keeps the Mac awake until the timer ends: 1, 4 or 8 hours, or no limit. |
| While agents work | Keeps the Mac awake while Claude, Codex, Kiro, Cursor or anything they started uses more than 5% of one CPU core. Lets it sleep 10 minutes after they go quiet. |

In every mode, Afterlid lets the Mac sleep when:
- the timer ends,
- the battery reaches 20%, or Low Power Mode turns on, while on battery,
- macOS reports a serious thermal state, for example in a bag,
- Afterlid quits.

If Afterlid crashes, the override stays on until Afterlid starts again or the Mac reboots. Every start turns it off first, and with Open at Login on, macOS restarts Afterlid right away.

## Why it needs your password

When a MacBook's lid closes on battery, macOS forces it to sleep. Apps built on `caffeinate` or power assertions can't stop that. On Apple Silicon the switch that can is `pmset -a disablesleep 1`, and it needs root.

**Enable Lid-Closed Mode** writes one file, `/etc/sudoers.d/afterlid`, owned by root and read-only:

```
<you> ALL=(root) NOPASSWD: /usr/bin/pmset -a disablesleep 0, /usr/bin/pmset -a disablesleep 1
```

sudo matches arguments exactly, so this allows those two commands and nothing else. Afterlid runs them with an argument list, never through a shell, and checks the file with `visudo` before installing it. The most a process running as you could do with it is keep your Mac awake or let it sleep.

To remove it, run `scripts/uninstall-sudo-rule.sh` or `sudo rm /etc/sudoers.d/afterlid`.

## How it compares

| | Lid closed on battery | Follows agent activity | Battery and heat cutoffs | License |
|---|---|---|---|---|
| Afterlid | Yes | Desktop apps and CLIs, by CPU | Both | MIT |
| [KeepingYouAwake](https://github.com/newmarcel/KeepingYouAwake) | No | No | Battery | MIT |
| [Amphetamine](https://apps.apple.com/app/amphetamine/id937984704) | With Power Protect | No | Battery | Closed source |
| [adrafinil](https://github.com/kageroumado/adrafinil) | Yes | CLI hooks | Heat | MIT |
| [Sleepless](https://github.com/Aboudjem/Sleepless) | Yes | No | Battery | MIT |

## Troubleshooting

`make report` reads `~/Library/Logs/Afterlid/events.jsonl` and prints how long the Mac was held awake, battery drain per hour with the lid closed, and any time it slept when it should have stayed awake. Paste its output into bug reports. The log never leaves your Mac. At 1 MB it moves to `events.1.jsonl` and a new one starts, so the logs never take more than about 2 MB.

## Build from source

Requires macOS 14 or later and Swift 6.4 (`swiftly install 6.4.3`).

```
make check     # formatting, lint, architecture and comment checks, tests, 100% core coverage
make install   # builds build/Afterlid.app and copies it to ~/Applications
```

Apps you build yourself aren't quarantined, so Gatekeeper doesn't prompt.

## Contributing

Contributions are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md) and the [Code of Conduct](CODE_OF_CONDUCT.md). Report security issues as described in [SECURITY.md](SECURITY.md).

## Credits

The no-root clamshell flag Afterlid also sets comes from [claude-keep-awake](https://github.com/AxGord/claude-keep-awake). The sudo rule follows [Sleepless](https://github.com/Aboudjem/Sleepless/security).

## License

[MIT](LICENSE)
