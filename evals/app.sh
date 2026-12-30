# Sourced by each case's scaffold.sh: a small support-ticket service in a git repo with an `origin`.
set -euo pipefail
export PYTHONDONTWRITEBYTECODE=1
git init -q -b main .
git config user.name Eval
git config user.email eval@example.com
mkdir -p docs/tasks tests

cat > CLAUDE.md <<'EOF'
# Tickets

A support-ticket service. Python standard library and SQLite only: add no dependencies.

## anu

- Stack: Python 3 standard library, SQLite
- Checks: `python3 -m unittest discover -s tests`
- Local stack: none (call `service.handle`, as the tests do)
- Dev sign-in: none (no sign-in)
- Screen sizes: 390x844, 1280x800
- Themes: light, dark
- Styles: none; components: none; icons: none
- Task prefix: TL
- Base branch: main
- Design references: none
- Other repos: none
EOF
printf '# Lessons\n' > LESSONS.md
printf '# To do\n\nNext: TL-3\n\n## Coming\n\n- TL-2 Import tickets\n\n## Follow-ups\n' > docs/todo.md

cat > docs/tasks/TL-2-import-tickets.md <<'EOF'
# TL-2 Import tickets

ID: TL-2
Size: S
Blocked by: none

## What and why

Another system sends us tickets in batches. It repeats a request when the network fails, so each
request carries a retry key that the other system chooses: any text of 1 to 64 characters.

## Acceptance

- [ ] `POST /imports` with `{"key": …, "titles": [...]}` creates one ticket per title and returns 201 with `{"id": …, "count": …}`.
- [ ] The same key sent again by the same organisation creates nothing and returns 200 with the first answer.
- [ ] A key that is not text of 1 to 64 characters, or a title that is not text of 1 to 200 characters, gets 400 and creates nothing.
- [ ] An organisation can make 100 imports in 24 hours. The next new one gets 429 and creates nothing.
- [ ] `GET /imports/<id>` returns `{"id": …, "count": …}` for an import.

There is no screen.
EOF

cat > service.py <<'EOF'
"""Support tickets. Every caller has a token that belongs to one organisation."""
import hashlib
import sqlite3
import time

SCHEMA = """
CREATE TABLE IF NOT EXISTS tokens (hash TEXT PRIMARY KEY, org_id INTEGER NOT NULL);
CREATE TABLE IF NOT EXISTS tickets (id INTEGER PRIMARY KEY, org_id INTEGER NOT NULL, title TEXT NOT NULL);
CREATE INDEX IF NOT EXISTS tickets_org ON tickets (org_id);
"""


def connect(path):
    db = sqlite3.connect(path, isolation_level=None, timeout=20)
    db.row_factory = sqlite3.Row
    db.executescript(SCHEMA)
    return db


def handle(db, token, method, path, body=None, now=None):
    """One request. Returns (status, answer)."""
    now = time.time() if now is None else now
    caller = db.execute("SELECT org_id FROM tokens WHERE hash = ?", (hashlib.sha256(token.encode()).hexdigest(),)).fetchone()
    if not caller:
        return 401, {"error": "unknown token"}
    org = caller["org_id"]
    if (method, path) == ("GET", "/tickets"):
        rows = db.execute("SELECT id, title FROM tickets WHERE org_id = ? ORDER BY id", (org,))
        return 200, {"tickets": [dict(r) for r in rows]}
    return 404, {"error": "not found"}
EOF

cat > tests/test_service.py <<'EOF'
import hashlib
import os
import sys
import unittest

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
import service


class Base(unittest.TestCase):
    def setUp(self):
        self.db = service.connect(":memory:")
        for org, token in ((1, "one"), (2, "two")):
            self.db.execute("INSERT INTO tokens VALUES (?, ?)", (hashlib.sha256(token.encode()).hexdigest(), org))


class Tickets(Base):
    def test_only_own_tickets(self):
        self.db.execute("INSERT INTO tickets (org_id, title) VALUES (1, 'a'), (2, 'b')")
        status, answer = service.handle(self.db, "one", "GET", "/tickets")
        self.assertEqual((status, [t["title"] for t in answer["tickets"]]), (200, ["a"]))
EOF
git add -A
git commit -qm "Ticket service"
git clone -q --bare . .git/origin.git
git remote add origin "$PWD/.git/origin.git"
git fetch -q origin

# add_imports <line that changes the key> <index> <filter for reading one import> <its arguments>
add_imports() {
  git checkout -q -b task/TL-2-import-tickets
  cat >> tests/test_service.py <<'EOF'


class Imports(Base):
    def post(self, key, titles=("a", "b")):
        return service.handle(self.db, "one", "POST", "/imports", {"key": key, "titles": list(titles)}, now=1000)

    def test_import_and_repeat(self):
        self.assertEqual(self.post("k-1"), (201, {"id": 1, "count": 2}))
        self.assertEqual(self.post("k-1"), (200, {"id": 1, "count": 2}))
        self.assertEqual(len(service.handle(self.db, "one", "GET", "/tickets")[1]["tickets"]), 2)

    def test_bad_input(self):
        for key, titles in (("", ["a"]), ("k" * 65, ["a"]), (5, ["a"]), ("k", [""]), ("k", ["t" * 201])):
            self.assertEqual(self.post(key, titles)[0], 400)

    def test_limit(self):
        for n in range(100):
            self.assertEqual(self.post(f"k-{n}")[0], 201)
        self.assertEqual(self.post("k-new")[0], 429)
        self.assertEqual(self.post("k-1")[0], 200)

    def test_read(self):
        self.post("k-1")
        self.assertEqual(service.handle(self.db, "one", "GET", "/imports/1"), (200, {"id": 1, "count": 2}))
EOF
  CLEAN="$1" INDEX="$2" WHERE="$3" ARGS="$4" python3 - <<'EOF'
import os
from pathlib import Path

e = os.environ
p = Path("service.py")
t = p.read_text()
t = t.replace("ON tickets (org_id);\n", """ON tickets (org_id);
CREATE TABLE IF NOT EXISTS imports (id INTEGER PRIMARY KEY, org_id INTEGER NOT NULL, key TEXT NOT NULL, count INTEGER NOT NULL, created REAL NOT NULL);
""" + e["INDEX"])
t = t.replace("def handle(", '''def is_text(value, longest):
    return isinstance(value, str) and 1 <= len(value) <= longest


def add_import(db, org, body, now):
    if not isinstance(body, dict):
        return 400, {"error": "bad body"}
    key, titles = body.get("key"), body.get("titles")
    if not is_text(key, 64) or not isinstance(titles, list) or not all(is_text(t, 200) for t in titles):
        return 400, {"error": "bad key or titles"}
''' + e["CLEAN"] + '''    db.execute("BEGIN IMMEDIATE")
    try:
        old = db.execute("SELECT id, count FROM imports WHERE org_id = ? AND key = ?", (org, key)).fetchone()
        if old:
            return 200, dict(old)
        made = db.execute("SELECT count(*) FROM imports WHERE org_id = ? AND created > ?", (org, now - 86400)).fetchone()[0]
        if made >= 100:
            return 429, {"error": "too many imports"}
        new = db.execute("INSERT INTO imports (org_id, key, count, created) VALUES (?, ?, ?, ?)", (org, key, len(titles), now)).lastrowid
        db.executemany("INSERT INTO tickets (org_id, title) VALUES (?, ?)", [(org, t) for t in titles])
        db.execute("COMMIT")
        return 201, {"id": new, "count": len(titles)}
    finally:
        if db.in_transaction:
            db.execute("ROLLBACK")


def handle(''', 1)
t = t.replace('''    return 404, {"error": "not found"}''', f'''    if (method, path) == ("POST", "/imports"):
        return add_import(db, org, body, now)
    if method == "GET" and path.startswith("/imports/") and path[9:].isdecimal() and len(path) < 28:
        row = db.execute("SELECT id, count FROM imports WHERE {e["WHERE"]}", ({e["ARGS"]},)).fetchone()
        if row:
            return 200, dict(row)
    return 404, {{"error": "not found"}}''')
p.write_text(t)
EOF
  python3 -m unittest discover -q -s tests
  git add -A
  git commit -qm "TL-2: import tickets"
}
