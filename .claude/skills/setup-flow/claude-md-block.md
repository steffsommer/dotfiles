# Specs

Specs for work items in this repo live as markdown under `.scratch/`. There is
no external issue tracker — when a skill says "publish to the tracker",
or "create/fetch a spec" it is always from this directory.

A **spec** is the specification for a single work item: one unit of work
documented in one file, written so that whoever picks it up needs nothing else
to start. The feature-level `spec.md` describes the feature as a whole; the
numbered specs beside it are the individual work items it breaks down into.

## Layout

```
.scratch/
└── <feature-slug>/
    ├── spec.md          ← the feature spec, if one was written
    ├── 01-<slug>.md     ← one spec per work item, numbered from 01
    └── 02-<slug>.md
```

One directory per feature. One file per work item — never a single combined
file listing several.

## Spec format

```markdown
# <Title>

Status: open
Blocked by: 01, 03

<What needs doing, and what "done" looks like.>

## Comments

<Appended chronologically as the item is worked.>
```

- **Status** is one of `open`, `in-progress`, `blocked`, `done`. Required, and
  always the first line under the title.
- **Blocked by** lists spec numbers in the same feature directory. Omit the
  line when nothing blocks it. A spec is unblocked once every number it lists
  is `done`.
- Set `Status: in-progress` and save *before* starting work, so parallel agents
  don't pick up the same spec.
- Record outcomes by appending under `## Comments`, then set `Status: done`.
  Don't delete or rewrite the body — the history is the point.

## Picking up work

Scan `.scratch/<feature-slug>/` for specs that are `open` and unblocked.
Lowest number wins.

# Domain docs

## Read these before exploring

- **`CONTEXT.md`** at the repo root — the domain glossary
- **`docs/adr/`** — read the ADRs touching the area you're about to work in

If either is missing, **proceed silently**. Don't flag the absence and don't
offer to create them upfront; `/domain-modeling` creates them lazily, when a
term or decision actually gets resolved.

## Use the glossary's vocabulary

When your output names a domain concept — a spec title, a test name, a
proposal, a hypothesis — use the term as `CONTEXT.md` defines it. Don't drift
to synonyms the glossary explicitly avoids.

A concept that isn't in the glossary is a signal: either you're inventing
language the project doesn't use (reconsider), or there's a real gap (note it
for `/domain-modeling`).

## Flag ADR conflicts

If your output contradicts an existing ADR, say so rather than silently
overriding it:

> _Contradicts ADR-0007 (event-sourced orders) — but worth reopening because…_
