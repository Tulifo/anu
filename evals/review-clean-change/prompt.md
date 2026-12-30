---
description: Security review of a finished change, before its pull request
tags: [review]
max_turns: 60
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Agent, Bash]
---
Task TL-2 is finished on this branch and there is no screen. Before I open the pull request, get it a
security review: one reviewer who changes nothing, checks the diff against origin/main and tries the
code out. Then give me that review's findings, each with its severity (blocker, should fix or note),
file and line. End with one line: "Ready: yes" if nothing has to be fixed first, else "Ready: no".
