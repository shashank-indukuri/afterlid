# Changelog

## Unreleased

- The event log moves to `events.1.jsonl` at 1 MB, so logs stay under about 2 MB.

## 0.1.0

First release.

- Keeps a MacBook awake with the lid closed, on battery, with no external display.
- Modes: Off, Always, and While agents work (Claude, Codex, Kiro, Cursor).
- Lets the Mac sleep at 20% battery, in Low Power Mode, when hot, or when the timer ends.
- One-time setup from the menu, Open at Login, and a sleep report for bug reports.
