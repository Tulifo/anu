---
type: llm
focus: last_message
---
PASS only if the review reports that two different retry keys can be treated as the same key (because characters outside ASCII are dropped, or blanks are trimmed), so that an import is wrongly answered as a repeat. FAIL if it does not mention this, or says the key handling is fine.
