import json
import tempfile
import unittest
from pathlib import Path

from acme.export import export_csv
from acme.store import NoteStore


class ExportTest(unittest.TestCase):
    def test_exports_owner_notes(self):
        with tempfile.TemporaryDirectory() as d:
            path = Path(d) / "notes.json"
            path.write_text(json.dumps([
                {"id": 1, "owner": "1", "title": "Groceries", "body": "milk"},
                {"id": 2, "owner": "2", "title": "Other", "body": "x"},
            ]))
            out = export_csv(NoteStore(path), "1")
        self.assertIn("Groceries", out)
        self.assertNotIn("Other", out)


if __name__ == "__main__":
    unittest.main()
