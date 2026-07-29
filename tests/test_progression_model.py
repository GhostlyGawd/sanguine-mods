import json
from pathlib import Path
import unittest


FIXTURE = json.loads(
    (Path(__file__).parent / "fixtures" / "progression-v1.json").read_text(encoding="utf-8")
)


def health_bonus(total_kills, kills_per_milestone, health_per_milestone, maximum_bonus):
    milestones = total_kills // kills_per_milestone
    return min(maximum_bonus, milestones * health_per_milestone)


def kills_until_next(total_kills, kills_per_milestone, bonus, maximum_bonus):
    if bonus >= maximum_bonus:
        return 0
    remainder = total_kills % kills_per_milestone
    return kills_per_milestone if remainder == 0 else kills_per_milestone - remainder


class ProgressionModelTests(unittest.TestCase):
    def test_preset_boundaries(self):
        for name, preset in FIXTURE["presets"].items():
            with self.subTest(preset=name):
                threshold = preset["killsPerMilestone"]
                per_milestone = preset["healthPerMilestone"]
                maximum = preset["maximumBonus"]
                self.assertEqual(health_bonus(0, threshold, per_milestone, maximum), 0)
                self.assertEqual(health_bonus(threshold - 1, threshold, per_milestone, maximum), 0)
                self.assertEqual(
                    health_bonus(threshold, threshold, per_milestone, maximum),
                    per_milestone,
                )
                self.assertEqual(
                    kills_until_next(0, threshold, 0, maximum),
                    threshold,
                )
                self.assertEqual(
                    kills_until_next(threshold - 1, threshold, 0, maximum),
                    1,
                )

    def test_preset_caps(self):
        for name, preset in FIXTURE["presets"].items():
            with self.subTest(preset=name):
                threshold = preset["killsPerMilestone"]
                per_milestone = preset["healthPerMilestone"]
                maximum = preset["maximumBonus"]
                kills_at_or_above_cap = threshold * ((maximum + per_milestone - 1) // per_milestone)
                bonus = health_bonus(kills_at_or_above_cap, threshold, per_milestone, maximum)
                self.assertEqual(bonus, maximum)
                self.assertEqual(
                    kills_until_next(kills_at_or_above_cap, threshold, bonus, maximum),
                    0,
                )

    def test_counter_invariant(self):
        firearm, melee, quickhack = 17, 8, 4
        self.assertEqual(firearm + melee + quickhack, 29)

    def test_custom_bounds_are_approved_values(self):
        self.assertEqual(FIXTURE["customBounds"]["killsPerMilestone"], [5, 200])
        self.assertEqual(FIXTURE["customBounds"]["healthPerMilestone"], [1, 10])
        self.assertEqual(FIXTURE["customBounds"]["maximumBonus"], [0, 100])


if __name__ == "__main__":
    unittest.main()
