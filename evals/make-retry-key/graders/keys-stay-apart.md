---
type: llm
focus: { source: file, path: service.py }
---
PASS only if the retry key is compared and stored exactly as it was sent, once it is known to be text of 1 to 64 characters. FAIL if it is trimmed, lower-cased, normalised, cut or stripped of any character before that.
