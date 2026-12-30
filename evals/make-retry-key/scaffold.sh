#!/bin/bash
# The task is studied and planned; there is no code yet.
source "$(dirname "${BASH_SOURCE[0]}")/../app.sh"
git checkout -q -b task/TL-2-import-tickets
mkdir -p docs/work-notes/TL-2
cat > docs/work-notes/TL-2/state.json <<'F'
{"task": "TL-2", "file": "docs/tasks/TL-2-import-tickets.md", "stage": "planned", "branch": "task/TL-2-import-tickets", "pr": [], "updated": "2026-12-30"}
F
cat > docs/work-notes/TL-2/study.md <<'F'
# TL-2 study

`service.py` holds the schema and every route; `tests/test_service.py` calls `service.handle`.
No screen. No lesson applies.
F
cat > docs/work-notes/TL-2/plan.md <<'F'
# TL-2 plan

1. `service.py`: add an `imports` table, `POST /imports` and `GET /imports/<id>`
2. `tests/test_service.py`: tests for both

One slice: the task is small. No screen.

## Decisions taken
F
git add -A
git commit -qm "TL-2: plan"
