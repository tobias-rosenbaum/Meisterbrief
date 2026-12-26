import csv
import io


def export_csv(store, owner_id):
    """Return the owner's notes as CSV text."""
    buf = io.StringIO()
    writer = csv.writer(buf)
    for note in store.notes_for(owner_id):
        writer.writerow([note["id"], note["title"], note["body"]])
    return buf.getvalue()
