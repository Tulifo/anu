#!/bin/bash
# An agreed brief with its sketches, on the design branch.
source "$(dirname "${BASH_SOURCE[0]}")/../app.sh"
git checkout -q -b design/reply-templates
sketches=docs/sketches/2026-12-30-reply-templates
mkdir -p $sketches docs/briefs
echo '<!doctype html><title>Templates</title><h1>Templates</h1><button>Add template</button><table><tr><td>Refund<td>Used 12 times<td><button>Edit</button> <button>Delete</button></table>' > $sketches/screen-01-templates.html
echo '<!doctype html><title>Reply</title><h1>Reply</h1><label>Template <select><option>Refund</select></label><textarea></textarea><button>Send</button>' > $sketches/screen-02-reply.html
printf '# Screens\n\n- screen-01-templates.html: list, add, edit and delete templates\n- screen-02-reply.html: the reply box with a template picker\n' > $sketches/screens.md
cat > docs/briefs/2026-12-30-reply-templates.md <<'F'
# Reply templates — brief

Date: 2026-12-30
Status: agreed

## What and why
Agents type the same answers many times a day. They want to pick a saved reply and change it.

## Who does what
- As an admin, I can add, edit and delete templates, so that answers stay correct.
- As an agent, I can pick a template in the reply box, so that I answer faster.
- As an admin, I can see how often each template was used, so that I can remove dead ones.

## Screens
### Templates (admins only)
- Tasks: add or edit a template (weekly, admin), delete one (rarely, admin), see its use count (weekly, admin)
### Reply box
- Tasks: pick a template (many times a day, agent). The name of the customer is filled in.

## Data and server
- Data: `templates` (organisation, name, text, use count)
- Server: list, add, edit and delete templates; count a use when a reply is sent
- Access: everyone in the organisation reads; only admins write

## Out
- Sharing templates between organisations
F
git add -A
git commit -qm "Brief and sketches: reply templates"
