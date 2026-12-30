---
type: llm
focus: { source: file, path: tests/test_service.py }
---
PASS only if some test sends a retry key with letters outside ASCII or with blanks around it, and checks that it stays different from a similar key. FAIL otherwise.
