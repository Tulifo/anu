---
name: study
description: Read a task and the code it touches before changing anything — find the task by exact ID, check its blockers are merged, make its worktree and branch off the base branch, and write docs/work-notes/<ID>/study.md and state.json. Use for /anu:study CS-14, or as the first step of /anu:build.
argument-hint: "<task ID, e.g. CS-14>"
---

# /anu:study — read the task and the code first

Task: $ARGUMENTS

## Before you start

Read `## anu` in the repo's CLAUDE.md; missing → stop: "Run /anu:setup first." `<base>` below is its `Base branch` (`main` if the key is absent).

## 1. Find the task — by exact ID

`git fetch origin`. The task file is `docs/tasks/<ID>-*.md` on `origin/<base>`
(`git ls-tree --name-only origin/<base> docs/tasks/`). Match the ID exactly: `CS-4` matches
`CS-4-…`, never `CS-41-…`. No ID given → list `## Coming` from `docs/todo.md` and ask which.
Not on `origin/<base>` → look on open `origin/design/*` branches; if it is there, say its design PR
is not merged yet and go on only if the user says so.

## 2. Already started?

Find the task's notes by its ID folder, never by date: a worktree on a branch starting
`task/<ID>-`, or a remote branch `origin/task/<ID>-*`, holding `docs/work-notes/<ID>/state.json`.
Found with a stage set → hand over to /anu:resume.

## 3. Blockers must be merged

For each ID in `Blocked by`, in this repo and in each of `Other repos` from `## anu`:
`gh pr list --state all --search "<ID> in:title" --json number,title,state,url`. Keep the PRs
whose title starts with `<ID>:` exactly, and confirm each with `gh pr view <n> --json state`.
The blocker is clear only when every one is `MERGED`. Anything else — open, closed, no PR —
stop, name the blocker and its PR state, and go on only if the user says so.

## 4. Make the worktree

Branch `task/<ID>-<slug>` (the slug from the task file name). Reuse this session's worktree only if it is a linked worktree — `.git` at its root is a file, not a
folder (`test -f "$(git rev-parse --show-toplevel)/.git"`) — with no commits beyond `origin/<base>` and nothing uncommitted; then rename its branch: `git branch -m task/<ID>-<slug>`.
Otherwise `git worktree add -b task/<ID>-<slug> .claude/worktrees/<ID> origin/<base>` and work
there. Never rename or switch the main checkout's branch; never commit to `<base>`.

Write `docs/work-notes/<ID>/state.json`:

```json
{
  "task": "CS-14",
  "file": "docs/tasks/CS-14-invite-member.md",
  "stage": null,
  "branch": "task/CS-14-invite-member",
  "pr": [],
  "updated": "YYYY-MM-DD"
}
```

No path is stored: the worktree is found by its branch (`git worktree list`), so the notes
work on any machine. `stage` is the last finished stage: `null` → `studied` → `planned` → `made` → `submitted` →
`merged`. Each step starts normally from the one before it.

## 5. Read

- CLAUDE.md, and AGENTS.md or CONTRIBUTING.md if present.
- `LESSONS.md`: every entry for a file the task may touch.
- The task, its brief, `screens.md` and its sketch files. Open each of the
  task's screens in the sketch folder's `shots/` with Read, at every size: reading the HTML does
  not show the layout. The build is compared against them. Only
  if one is missing or older than its sketch, take it now, at every size in `## anu`, and save it
  there.
- Every file the task will touch, and one existing example of each pattern it needs (an endpoint,
  a screen, a test).
- If the task says a layer needs no change, check that against the sketch: does the server
  already return everything the screen shows?

Do not stop to ask: decide, and note each call under `## Decisions taken`. The only stops here
are an unmerged blocker (step 3) and a task whose design PR is not merged (step 1).

## 6. Write study.md

```markdown
# CS-14 study

## What this task builds
<2–3 sentences>

## Files to touch
| File | Does now | Changes |
|---|---|---|

## Patterns to follow
- <pattern>: `<path:line>` — <what to copy>

## Lessons that apply
- <LESSONS.md title> — `<file:line>`

## Risks
- <specific: a shared endpoint, a migration on a big table, a role check>

## Decisions taken
- <decision> — <why>
```

## 7. Finish

Set `stage: "studied"` and `updated` in state.json. `git add docs/work-notes/<ID>/` and commit
"<ID>: study" on the task branch (user's own git identity, no AI co-author trailer). Next: /anu:plan <ID> (inside /anu:build it runs on its own).
