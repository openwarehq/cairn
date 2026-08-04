---
created: {{TODAY}}
tags:
  - project
project: {{NAME}}
---

<!-- Template. Copy to projects/<name>/<name>.md and replace {{NAME}} throughout.
     The installer deliberately leaves {{NAME}} in place here — this file is the
     mould, not a note. -->

# {{NAME}}

One paragraph: what this is, who it is for, and what it replaces or beats. If you
cannot write this without hedging, that is the actual current focus.

- **Repo:** `~/code/{{NAME}}`
- **Live:** https://
- **Stack:** 

## Architecture

The shape of it, in the fewest words that would let you rebuild it. Not a file
listing — the *decisions*. Where state lives, what talks to what, what is the one
component everything else depends on.

## Decisions

Each one: what was chosen, what it was chosen over, and **why**. The why is the
whole value — six months from now you will remember the choice and not the reason,
and without the reason you will relitigate it.

- **Chose X over Y** because …

## Gotchas

The things that cost you an afternoon. Be specific enough to be searchable — include
the error text you actually saw, because that is what you will paste into a search
box next time.

- …

## What this does not do

Scope you have deliberately excluded, and why. Stops you re-solving a problem you
already decided not to have.

## Next action

The one thing. Mirrored into `00-index/active-tasks.md`.
