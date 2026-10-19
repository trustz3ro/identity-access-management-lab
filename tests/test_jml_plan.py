import csv
import io
import sys
import tempfile
import unittest
from contextlib import redirect_stdout
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts/python"))
from generate_jml_plan import (  # noqa: E402
    EVENT_HEADERS, MEMBERSHIP_HEADERS, ROLE_HEADERS, USER_HEADERS, generate_plan,
)


class MoverStatusTests(unittest.TestCase):
    def generate_mover(self, status):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            inputs = [
                ("users.csv", USER_HEADERS, [[
                    "TZ1001", "Avery", "Collins", "acollins", "IT",
                    "Help Desk Analyst", "Casey Brooks", status,
                ]]),
                ("roles.csv", ROLE_HEADERS, [
                    ["Help Desk Analyst", "IT", "GG-All-Employees;GG-HelpDesk-Analysts", "false"],
                    ["Security Analyst", "Security", "GG-All-Employees;GG-Security-Analysts;GG-Security-Log-Readers", "false"],
                ]),
                ("memberships.csv", MEMBERSHIP_HEADERS, [
                    ["acollins", "GG-All-Employees", "Role-Based", "HR-001"],
                    ["acollins", "GG-HelpDesk-Analysts", "Role-Based", "HR-001"],
                ]),
                ("events.csv", EVENT_HEADERS, [[
                    "JML-TEST", "Mover", "2026-09-23", "TZ1001", "Avery",
                    "Collins", "acollins", "IT", "Help Desk Analyst",
                    "Security", "Security Analyst", "Casey Brooks", "HR-002",
                ]]),
            ]
            paths = []
            for filename, headers, rows in inputs:
                path = root / filename
                with path.open("w", newline="", encoding="utf-8") as target:
                    writer = csv.writer(target)
                    writer.writerow(headers)
                    writer.writerows(rows)
                paths.append(path)
            output = root / "plan.csv"
            with redirect_stdout(io.StringIO()):
                result = generate_plan(*paths, output)
            with output.open(newline="", encoding="utf-8") as source:
                rows = list(csv.DictReader(source))
            self.assertEqual(len(rows), 1)
            return result, rows[0]

    def test_departing_mover_is_invalid_without_actions(self):
        result, row = self.generate_mover("Departing")
        self.assertEqual(result, 1)
        self.assertEqual(row["validation_status"], "Invalid")
        self.assertIn("Mover identity must be Active.", row["notes"])
        self.assertIn("No actions planned: mover event is invalid.", row["notes"])
        for field in ("account_action", "ou_action", "groups_to_add", "groups_to_remove"):
            with self.subTest(field=field):
                self.assertEqual(row[field], "")

    def test_active_mover_retains_expected_actions(self):
        result, row = self.generate_mover("Active")
        self.assertEqual(result, 0)
        self.assertEqual(row["validation_status"], "Ready")
        self.assertEqual(row["groups_to_add"], "GG-Security-Analysts;GG-Security-Log-Readers")
        self.assertEqual(row["groups_to_remove"], "GG-HelpDesk-Analysts")
        self.assertEqual(row["account_action"], "Update department and job title")
        self.assertEqual(row["ou_action"], "Move from OU=IT to OU=Security")


if __name__ == "__main__":
    unittest.main()
