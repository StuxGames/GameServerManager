import unittest

import semantic_version as semver

from app.versions import supported_versions

V = semver.Version


class SupportedVersionsTest(unittest.TestCase):
    def test_skips_branch_and_short_tags(self):
        # What Docker Hub lists for stuxgames/flappierace, newest pushed first
        tags = ["latest", "staging", "26", "26.12", "26.12.11", "test", "1", "1.0", "1.0.2", "main"]
        self.assertEqual(supported_versions(tags, 5), [V("26.12.11"), V("1.0.2")])

    def test_keeps_the_newest(self):
        tags = ["1.0.0", "1.0.1", "1.0.2", "26.12.11", "26.12.1100", "26.12.1101"]
        self.assertEqual(supported_versions(tags, 3), [V("26.12.1101"), V("26.12.1100"), V("26.12.11")])

    def test_date_versions_sort_in_release_order(self):
        # The SemVer form of a Date Version keeps same-day releases in order, above v1's tags
        self.assertTrue(V("26.12.1101") > V("26.12.1100") > V("26.12.11") > V("1.0.2"))

    def test_no_versions(self):
        self.assertEqual(supported_versions(["latest", "main", "26"], 5), [])
        self.assertEqual(supported_versions([], 5), [])

    def test_duplicates_count_once(self):
        self.assertEqual(supported_versions(["1.0.2", "1.0.2"], 5), [V("1.0.2")])


if __name__ == "__main__":
    unittest.main()
