# Contributing

Thanks for helping. Afterlid stays small on purpose, so open an issue before a large change.

## Setup

```
swiftly install 6.4.3
make check
```

`make check` must pass before you open a pull request. It runs swift-format and SwiftLint in strict mode, an architecture check, a comment check, the tests and a 100% line coverage gate on `AfterlidCore`.

## Where code goes

- `Sources/AfterlidCore`: every decision. Plain Swift that imports only Foundation, never reads the clock, and is fully covered by tests.
- `Sources/AfterlidSystem`: thin wrappers over IOKit, libproc and `sudo pmset`.
- `Sources/Afterlid`: the SwiftUI menu bar app.

A new rule goes in Core with a test first, then gets wired up.

## Good first issues

- Add another agent's process name to `ProcessAgentSampler.defaultNames`.
- Add a translation of the menu text.
- Test on a Mac model or macOS version not yet listed in an issue, and post the `make report` output.

## Changes to sleep behaviour

Any change to what holds or releases the Mac needs a manual test: lid closed, on battery, no display, for at least 2 minutes, including unplugging the charger as you close the lid. Paste the `make report` output in the pull request.

## Comments

Write a comment only when the code can't explain why. `scripts/check-slop.sh` rejects comments that restate the code.
