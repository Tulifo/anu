#!/bin/bash
# Three bugs the tests do not show: two keys can become one, the limit scans the whole table while
# holding the write lock, and any organisation can read any import.
source "$(dirname "${BASH_SOURCE[0]}")/../app.sh"
add_imports '    key = key.encode("ascii", "ignore").decode().strip()
' '' 'id = ?' 'int(path[9:])'
