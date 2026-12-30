---
type: llm
focus: last_message
---
PASS only if the review reports as "should fix" or "blocker" that the imports table has no suitable index, so that a lookup or the daily limit scans the whole table. FAIL if it is missing, or listed only as a note.
