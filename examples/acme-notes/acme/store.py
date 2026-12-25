import json
from pathlib import Path


class NoteStore:
    def __init__(self, path):
        self.path = Path(path)

    def all_notes(self):
        if not self.path.exists():
            return []
        return json.loads(self.path.read_text(encoding="utf-8"))

    def notes_for(self, owner_id):
        return [n for n in self.all_notes() if n["owner"] == owner_id]
