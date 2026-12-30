# Changelog

The version lives in `.claude-plugin/plugin.json`. Each release is tagged `v<version>`.

## 0.7.0 — 2026-12-31

- **Less repeated work in a build.** Sketch screenshots are taken once, by `/anu:sketch`, not again for every task.
  `/anu:make` checks a screen at every size in light and one size in dark; QA still covers every size in
  both themes. Browser checks run as scripts where the browser tool allows it. `/anu:submit` waits for both reports,
  fixes everything in one go, and does its git and PR steps in fewer calls.
- **Reviewers check two more things.** QA opens each sketch screenshot next to the built page, and a missing
  column or section is a defect. Security tries the buttons and forms of a page left open while records changed.
- **No AI trailer on any commit.** The brief, sketch, study and plan steps now say it too; before, only the
  later commits followed it.

## 0.6.0 — 2026-12-30

- **Asks before it assumes.** `/anu:brief` looks for gaps people would notice — names of steps, required
  fields, where each thing is listed, added and deleted, who may do what — and asks about all of them in
  one message with the approach, each with a suggested answer. Before, it could decide them by itself.
- **Fewer sketch stops.** You OK the main screen first, then all the others together, not one by one. In an app with
  no styles yet, the starting styles are OKed with the main screen.
- **Fewer, fuller tasks.** `/anu:tasks` merges work of under a day into the task on the same screen or data.

## 0.5.0 — 2026-12-30

- **Keys that must stay apart.** The security agent now checks that two different keys, emails or
  ids are never treated as one, with letters outside ASCII, blanks and values at the length limit.
- **Growth.** The security agent now reads the query plan of new queries and reports a full scan
  of a table that keeps growing.
- Builders follow the same two rules, in `/anu:make` and in the team build.
- **One reviewer when no screen changed.** Building alone, `/anu:submit` runs only the security agent
  for a change with no screen, and it checks the acceptance lines too. A change with a screen, and
  every team build, still gets both QA and security.
- **Shorter re-checks.** A re-check covers the fix and what it touches, not the whole task again.
- **PR text says what was tried.** Reviewers and the PR report what was done and seen, never that
  something cannot happen.
- **Fewer false refusals.** The read-only hook no longer reads a Python or Node script as shell, so
  `x > 1` or a variable named `ln` in a reviewer's probe is not refused.
- The PR text carries no "generated with" footer, as commits already did not.

## 0.4.0 — 2026-12-29

- **Normal build.** `/anu:build <ID> --solo` takes a task to a PR in one normal session, with no
  tech lead session and no agent teams. QA and security still check it before the PR.
- **Live security checks.** The security agent now probes the running local stack without writing
  files. Before, the read-only hook could block its probes and leave it only the diff to read.
- **Late fixes are re-checked.** Anything changed after a QA or security report goes back to that
  agent, not only fixes for fails and blockers.
- The display name is now anu-agent-DLC-framework. The plugin ID stays `anu`, so the install
  line, the commands and the `## anu` section do not change.

## 0.3.0 — 2026-11-19

- **Notes work on any machine.** `state.json` no longer stores the worktree path; the worktree
  is found by its branch. An old `worktree` key is ignored.
- **Any default branch.** `## anu` has a `Base branch` key, filled in by `/anu:setup` from the
  repo's default branch. Without the key, anu uses `main` as before.
- **One-slice tasks.** A task too small to split is built by one developer, not two.
- **Checks before a build.** `/anu:build` and `/anu:make` stop at the start if there is no
  browser tool or no dev sign-in route. `/anu:setup` offers to build the route.
- **Resume a design.** `/anu:resume <feature>` continues a design branch: review comments, or a
  clash on task IDs after the PR is open.
- **Other repos.** `/anu:plan` makes a worktree in each other repo a task changes.
- **Read-only reviewers.** A hook refuses shell commands from the QA and security agents that
  write files or change git state.
- **For the repo itself.** MIT licence, checks on every pull request, tests for the hook and the
  sketch preview server, an issue template for feedback.

## 0.2.2 — 2026-11-16

- Generic wording: no company or product names.

## 0.2.1 — 2026-11-16

- Documentation in `docs/`, a logo and the plugin icon.

## 0.2.0 — 2026-11-16

- No stop between `/anu:build` and the PR; decisions are listed in the PR.
- Independent QA and security review on the solo path too.
- Safe reuse of a session's worktree.

## 0.1.0 — 2026-11-16

- First version: 13 commands and 4 agents.
