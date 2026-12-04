import importlib.util
import json
import tempfile
import unittest
from pathlib import Path

spec = importlib.util.spec_from_file_location("sleep_report", Path(__file__).with_name("sleep-report.py"))
sleep_report = importlib.util.module_from_spec(spec)
spec.loader.exec_module(sleep_report)


def record(minute, holding=True, lid=True, ac=False, battery=80, gap=None, reason=None, error=None):
    return {
        "time": f"2026-12-04T10:{minute:02d}:00Z",
        "mode": "always",
        "holding": holding,
        "reason": reason,
        "lidClosed": lid,
        "power": {"onAC": ac, "batteryPercent": battery, "lowPowerMode": False, "thermal": 0},
        "agentCPUFraction": 0,
        "gapSeconds": gap,
        "error": error,
    }


class SleepReportTests(unittest.TestCase):
    def run_on(self, records):
        with tempfile.NamedTemporaryFile("w", suffix=".jsonl", delete=False) as handle:
            handle.write("\n".join(json.dumps(r) for r in records))
        return sleep_report.summarise(sleep_report.load(Path(handle.name)))

    def test_counts_lid_closed_hold_and_battery_drain(self):
        stats, sleeps, drain, _, errors = self.run_on([record(0, battery=80), record(30, battery=75)])
        self.assertEqual(stats["held_lid_closed"], 1800)
        self.assertEqual(drain, [(1800, 5)])
        self.assertEqual((sleeps, errors), ([], []))

    def test_flags_sleep_while_held(self):
        _, sleeps, _, _, _ = self.run_on([record(0), record(40, gap=2400)])
        self.assertEqual(len(sleeps), 1)

    def test_sleep_after_release_is_expected(self):
        _, sleeps, _, reasons, _ = self.run_on([record(0, holding=False, reason="lowBattery"), record(40, gap=2400)])
        self.assertEqual(sleeps, [])
        self.assertEqual(reasons["lowBattery"], 1)

    def test_drain_ignored_while_charging(self):
        _, _, drain, _, _ = self.run_on([record(0, ac=True), record(30, ac=True)])
        self.assertEqual(drain, [])

    def test_errors_are_collected(self):
        *_, errors = self.run_on([record(0, holding=False, error="IOServiceOpen failed")])
        self.assertEqual(len(errors), 1)


if __name__ == "__main__":
    unittest.main()
