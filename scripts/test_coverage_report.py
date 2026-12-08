import unittest
from importlib.machinery import SourceFileLoader
from pathlib import Path

module = SourceFileLoader("coverage_report", str(Path(__file__).with_name("coverage-report.py"))).load_module()

class CoverageReportTest(unittest.TestCase):
    def test_aggregates_overlapping_records(self):
        result = module.summarize("SF:lib/a.dart\nDA:1,0\nDA:2,1\nend_of_record\nSF:lib/a.dart\nDA:1,3\nend_of_record\nSF:lib/b.dart\nDA:4,0\nend_of_record")
        self.assertEqual((result["covered"], result["total"]), (2, 3))
        self.assertEqual(result["percent"], 66.67)

    def test_empty_input_is_not_success(self):
        with self.assertRaises(ValueError):
            module.summarize("")

if __name__ == "__main__":
    unittest.main()
