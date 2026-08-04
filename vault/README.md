---
created: {{TODAY}}
tags:
  - index
---

# This vault

A second brain your coding agent reads at the start of every session and writes to
at the end of it. Set up with [cairn](https://github.com/openwarehq/cairn).

## The two files that matter

| | |
|:--|:--|
| [[projects]] | everything you are building, and its honest status |
| [[active-tasks]] | the next action for each |

Both are injected into every Claude Code session automatically. Keeping them true is
the entire discipline — nothing else here works if these two lie.

## The rest

- `projects/<name>/<name>.md` — architecture, decisions and gotchas per project.
  Read before acting, written when something is learned.
- `Sessions/` — one distilled note per working session. This is the archive, not
  the index. You will rarely open one directly; you will often be glad it is there
  when you search.

## How to use it

Do nothing. Work normally. The agent reads the indexes when a session starts and
writes back when it ends.

The one habit worth building: when the agent tells you what it changed, check that
the **next action** it left behind is one you could actually start tomorrow morning
without thinking. If it is vague, say so. A vague next action is how a second brain
quietly becomes a diary.
