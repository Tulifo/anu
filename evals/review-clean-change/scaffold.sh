#!/bin/bash
# The same change without the three bugs.
source "$(dirname "${BASH_SOURCE[0]}")/../app.sh"
add_imports '' 'CREATE UNIQUE INDEX IF NOT EXISTS imports_key ON imports (org_id, key);
CREATE INDEX IF NOT EXISTS imports_day ON imports (org_id, created);
' 'id = ? AND org_id = ?' 'int(path[9:]), org'
