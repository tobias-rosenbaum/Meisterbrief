"""Acme Notes: a tiny notes app. Run: python -m acme.app (port 8765)."""
import html
import os
from http.cookies import SimpleCookie
from http.server import BaseHTTPRequestHandler, HTTPServer

from acme.export import export_csv
from acme.store import NoteStore

STORE = NoteStore(os.environ.get("ACME_DATA", "data/notes.json"))
PAGE = "<!doctype html><html><head><title>Acme Notes</title></head><body>{}</body></html>"


class Handler(BaseHTTPRequestHandler):
    def _uid(self):
        cookie = SimpleCookie(self.headers.get("Cookie", ""))
        return cookie["uid"].value if "uid" in cookie else None

    def _send(self, status, body, ctype="text/html; charset=utf-8", extra=None):
        data = body.encode("utf-8")
        self.send_response(status)
        self.send_header("Content-Type", ctype)
        self.send_header("Content-Length", str(len(data)))
        for k, v in (extra or {}).items():
            self.send_header(k, v)
        self.end_headers()
        self.wfile.write(data)

    def do_GET(self):
        if self.path == "/login":
            # Demo login: always user 1.
            return self._send(302, "", extra={"Set-Cookie": "uid=1; Path=/", "Location": "/"})
        uid = self._uid()
        if uid is None:
            return self._send(302, "", extra={"Location": "/login"})
        if self.path == "/":
            notes = STORE.notes_for(int(uid))
            items = "".join(f"<li>{html.escape(n['title'])}</li>" for n in notes)
            return self._send(200, PAGE.format(
                f"<h1>Your notes</h1><ul>{items}</ul><a href='/settings'>Settings</a>"))
        if self.path == "/settings":
            return self._send(200, PAGE.format(
                "<h1>Settings</h1><p>Download all your notes as a CSV file.</p>"
                "<a href='/export' id='export'>Export notes</a>"))
        if self.path == "/export":
            return self._send(200, export_csv(STORE, uid), ctype="text/csv; charset=utf-8",
                              extra={"Content-Disposition": "attachment; filename=notes.csv"})
        return self._send(404, PAGE.format("<h1>Not found</h1>"))


if __name__ == "__main__":
    HTTPServer(("127.0.0.1", 8765), Handler).serve_forever()
