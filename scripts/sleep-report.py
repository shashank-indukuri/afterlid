#!/usr/bin/env python3
"""Summarise ~/Library/Logs/Afterlid/events.jsonl and fail if the Mac slept while Afterlid held it awake."""

import json
import sys
from collections import Counter
from datetime import datetime
from pathlib import Path

LOG = Path.home() / "Library/Logs/Afterlid/events.jsonl"


def load(path):
    records = []
    for line in path.read_text().splitlines():
        if line.strip():
            record = json.loads(line)
            record["time"] = datetime.fromisoformat(record["time"].replace("Z", "+00:00"))
            records.append(record)
    return records


def summarise(records):
    stats = Counter()
    unexpected_sleeps = []
    drain = []
    for before, after in zip(records, records[1:]):
        seconds = (after["time"] - before["time"]).total_seconds()
        if after.get("gapSeconds") and before["holding"]:
            unexpected_sleeps.append((before["time"], after["gapSeconds"]))
            continue
        if not before["holding"]:
            continue
        stats["held"] += seconds
        if before["lidClosed"]:
            stats["held_lid_closed"] += seconds
            on_battery = not before["power"]["onAC"] and not after["power"]["onAC"]
            start, end = before["power"].get("batteryPercent"), after["power"].get("batteryPercent")
            if on_battery and start is not None and end is not None:
                drain.append((seconds, start - end))
    reasons = Counter(r["reason"] for r in records if not r["holding"] and r.get("reason"))
    errors = [r for r in records if r.get("error")]
    return stats, unexpected_sleeps, drain, reasons, errors


def hours(seconds):
    return f"{seconds / 3600:.1f} h"


def main():
    path = Path(sys.argv[1]) if len(sys.argv) > 1 else LOG
    if not path.exists():
        print(f"No log at {path}. Turn Afterlid on first.")
        return 1
    records = load(path)
    if not records:
        print(f"{path} is empty.")
        return 1
    stats, sleeps, drain, reasons, errors = summarise(records)
    days = (records[-1]["time"] - records[0]["time"]).total_seconds() / 86400
    print(f"Log: {path} ({len(records)} records over {days:.1f} days)")
    print(f"Held awake: {hours(stats['held'])}, with the lid closed: {hours(stats['held_lid_closed'])}")
    drain_seconds = sum(s for s, _ in drain)
    if drain_seconds:
        per_hour = sum(p for _, p in drain) / (drain_seconds / 3600)
        print(f"Battery drain, lid closed on battery: {per_hour:.1f}% per hour over {hours(drain_seconds)}")
    print("Releases: " + (", ".join(f"{k} {v}" for k, v in reasons.most_common()) or "none"))
    for record in errors:
        print(f"ERROR {record['time']:%Y-%m-%d %H:%M} {record['error']}")
    for when, gap in sleeps:
        print(f"SLEPT WHILE HELD {when:%Y-%m-%d %H:%M} for {gap / 60:.0f} min")
    ok = not sleeps and not errors
    print("PASS" if ok else "FAIL")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
