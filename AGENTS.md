# Working on Afterlid

`make check` is the contract. If it passes, the change is mechanically acceptable; these notes cover only what it can't check.

## Layout
- `Sources/AfterlidCore`: every decision, pure Swift, Foundation only, 100% line coverage.
- `Sources/AfterlidSystem`: thin IOKit and libproc adapters behind the protocols in `Ports.swift`. No logic worth testing lives here.
- `Sources/Afterlid`: the SwiftUI menu bar app. Wiring only.

## Judgment calls
- New behaviour goes in Core first, with a test, then gets wired up. If a rule can't be tested in Core, ask whether it is needed.
- When a review comment could be caught by a script, add the script to `scripts/` and to `make check` instead of adding a line here.
- Keep the menu to the controls people use every day. Settings that only matter during testing belong in the event log, not the UI.
- Any change to what holds or releases the Mac needs a fresh lid-closed run on battery with no display, checked with `make report`.
