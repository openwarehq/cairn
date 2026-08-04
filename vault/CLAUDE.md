# Second brain — operating rules for every session

I keep a cross-machine second brain as a plain-markdown Obsidian vault at
**`{{VAULT}}`**. It is the source of truth for my projects, their status, and what
is next. Treat it as authoritative.

## At session start, before acting

1. **Read** `{{VAULT}}/00-index/projects.md` and `{{VAULT}}/00-index/active-tasks.md`.
   A SessionStart hook injects both — but if they are not in context, read them.
2. For whichever project the work touches, **read** `{{VAULT}}/projects/<name>/<name>.md`
   for architecture, decisions and gotchas.
3. Do not ask me to re-explain a project that is documented there. Use the brain.

## Before answering anything about my projects

**Search the vault first** and use what is there. Never answer from assumption when
the brain has the fact. If the vault and your memory disagree, the vault wins — and
if the vault is wrong, fix the vault.

## When meaningful work is done

1. Append a **distilled** dated note to `{{VAULT}}/Sessions/`, named
   `YYYY-MM-DD_<short-topic-slug>.md`. Record: what changed, the decisions and *why*,
   the gotchas, and the **new next action**.
2. **Update** `00-index/active-tasks.md` and `00-index/projects.md` so they stay true.
3. A Stop hook commits and pushes. You do not need to push — just write the files.

### What "distilled" means

This is the rule the whole system stands on. A session note is not a transcript and
not a changelog.

**Write down:** what you decided and the reason, what surprised you, what broke and
why, the number you measured, the thing you would have got wrong without being told.

**Leave out:** what you did step by step, anything recoverable from `git log`, and
anything you would be able to re-derive by reading the code for two minutes.

The test: *would this have saved me an hour if I had read it before starting?* If not,
it does not go in. A vault of transcripts is worse than no vault, because it costs
context to read and returns nothing.

## Conventions

- **Frontmatter** on every note: `created: YYYY-MM-DD`, `tags: [...]`, plus
  `project: <name>` on project and session notes.
- **Tags in use:** `session`, `project`, `index`, `tasks`, `decision`, `gotcha`.
  Reuse these. Do not invent parallel tags — two tags for one idea is how a vault
  stops being searchable.
- **Link** related notes with `[[wikilinks]]`. A project name resolves to
  `projects/<name>/<name>.md`. Link generously: a link you write today is a path
  the graph can show you in six months.
- **Folders:** `00-index/`, `projects/<name>/`, `Sessions/` — capital S, always.
  macOS is case-insensitive and git is not, which is a genuinely annoying afternoon.

## What does not go in the vault

Raw chat transcripts, secrets, tokens, and large binaries. Distilled knowledge only.
The sync hook redacts common credential shapes before committing, but that is a
backstop and not permission to paste a key into a note.
