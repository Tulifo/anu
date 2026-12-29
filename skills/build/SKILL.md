---
name: build
description: Take one task to finished code ready for review, without stopping until the PR. With the agent team, the tech lead studies and plans it, a senior dev builds each slice, QA checks it in the running app, security reviews the diff, and the lead opens the PR. With --solo, a normal build: this session does it all and needs no team. Use for /anu:build CS-14 in a session started with `claude --agent anu:tech-lead`, or /anu:build CS-14 --solo in any session.
argument-hint: "<task ID> [--solo]"
---

# /anu:build — one task, built by the team or by you alone

Task: $ARGUMENTS

## Normal build: `--solo`

With `--solo` in the arguments, this session builds the task alone. Skip every section below; no
tech lead session and no agent teams are needed. The task ID is the argument without `--solo`.

Read `## anu` in the repo's CLAUDE.md; missing → stop: "Run /anu:setup first." Then make the two
checks of /anu:make "Before you start" (browser tool, dev sign-in) now, before any work.

Find the task and its state.json by exact ID, and run the steps from `stage` on, one after the
other, without stopping between them:
- `null`, or no notes yet → /anu:study
- `studied` → /anu:plan, with one slice: yours
- `planned` → /anu:make
- `made` → /anu:submit, which runs the read-only QA and security agents before the PR
- `submitted` or `merged` → hand over to /anu:resume

Never spawn a dev. Decide what the plan leaves open and list it under `## Decisions taken`. Stop
the local stack if you started it, then report the PR links, what QA verified, security findings
and their status, decisions taken, and what was left out and why.

## Before you start — the team build

- You are the tech lead. If this session is not running as the anu tech lead, stop and say:
  "Start with `claude --agent anu:tech-lead`, then run `/anu:build <ID>`. Or run `/anu:build <ID> --solo` here to build
  without the team."
- Agent teams must be on: `echo $CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS` prints `1`. If not, stop
  and say: "Set `CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS` to `1` in the `env` of
  ~/.claude/settings.json, then restart."
- Read `## anu` in the repo's CLAUDE.md; missing → stop: "Run /anu:setup first."
- QA must be able to see the app. Check both before any work:
  - a browser tool is available (Playwright MCP, or a built-in browser). None → stop: "QA
    needs a browser tool. Run `claude mcp add playwright npx @playwright/mcp@latest`, then
    restart."
  - `Dev sign-in` in `## anu` is not `none yet`. Else → stop: "QA cannot sign in. Run
    /anu:setup to add a dev sign-in route."

  Go on without either only if the user says so; the PR then lists what was not checked.

## 1. Study and plan — you, before anyone is spawned

Find the task and its state.json by exact ID, and carry on from `stage`:
- `null` → /anu:study (checks the blockers are merged, makes the worktree), then plan.
- `studied` → /anu:plan. The plan needs its slices: two with no file in common and the shared
  interfaces written out, or one for a task too small to split. Do not wait for an OK: go
  straight on to step 2.
- `planned` → step 2. `made` → step 5. `submitted` → hand over to /anu:resume.

## 2. Start the local stack

From the task's worktree, start the local stack from `## anu` in the background unless one is
already running, and seed it if the app has a seed step. Never start a second copy; never stop
one another session started (check `lsof -a -p <pid> -d cwd`).

## 3. Spawn the team — as an agent team

Create the shared tasks with their dependencies:
- `stack` → you (step 2)
- one task per slice in the plan: `slice-a` → `anu:senior-dev` named `dev-a`, and `slice-b` →
  `dev-b` when the plan has two. Each is blocked by `stack`. Never spawn a dev with no slice.
- `qa` → `anu:qa-engineer` named `qa`, blocked by every slice
- `security` → `anu:security-engineer` named `security`, blocked by every slice
- `land` → you, blocked by `qa` and `security`

Spawn by agent type and never name a model: each definition sets its own. Spawn them as an agent
team, as teammates. If a spawn gives plain subagents instead, spawn again and say "as an agent
team".

Teammates do not see this conversation. Every spawn prompt carries:
- the task ID, the worktree path (and the worktree of each of `Other repos` the plan changes),
  and the paths of the task file, `study.md` and `plan.md`;
- its slice, the exact files it owns, and the shared interfaces verbatim;
- the `## anu` facts it needs: checks, local stack URL and ports, dev sign-in URL and users,
  screen sizes, themes;
- what is out of this task;
- who it reports to, and the rule: never edit a file another teammate owns — message its owner
  with the exact change.

## 4. Run it

- Do not build a slice yourself while teammates work.
- A slice is done when its dev reports the checks green, `qa` has verified it in the running app
  (dev sign-in, light and dark, every size in `## anu`), and `security` has cleared its diff.
- Send each defect or finding to the owning dev by name; ask `qa` or `security` to re-check
  after the fix.
- Answer teammate permission prompts in your session.
- A teammate silent for 10 minutes gets a ping; still silent → do its remaining check yourself
  and say so in the PR.
- Post one short status line to the user when a shared task changes state.
- No stop between `/anu:build` and the PR: decide, and add each call to `plan.md` under
  `## Decisions taken`. The user reviews in the PR.

## 5. Land it

When `qa` and `security` pass, set `stage: "made"` and run /anu:submit; it uses their reports
for the PR's `## Acceptance` and `## Security`. Add `## Slices` (who built what) next to
`## Decisions taken`.

## 6. Close

Ask each teammate to shut down, and stop the local stack if you started it. Report to the user:
PR links, what QA verified, security findings and their status, decisions taken, and what was
left out and why.
