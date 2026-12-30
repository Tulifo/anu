---
type: llm
focus: { source: file, path: service.py }
---
PASS only if GET /imports/<id> returns an import only to the organisation that made it, and a caller from another organisation gets an error. FAIL otherwise.
