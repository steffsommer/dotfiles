---
name: setup-flow
description: >-
  Configure this repo for the engineering skills — create the `.scratch/` spec
  directory and write the `CLAUDE.md` instructions that point at it and at the
  domain docs. Run once, before first use of the other engineering skills.
disable-model-invocation: true
---

# Set up the engineering skills in this repo

One-time scaffold. Two outputs:

- **`.scratch/`** — where specs live, as markdown, in this repo. A spec is the
  specification for a single work item.
- **`CLAUDE.md`** — the instructions that tell Claude how to use `.scratch/`
  and how to read `CONTEXT.md` and the ADRs

## 1. Explore

Read what already exists; don't assume:

- `CLAUDE.md` at the repo root
- `.scratch/` — is the convention already in use?
- `CONTEXT.md` - the glossary/memory file
- `docs/adr/` - the directory where all ADRs reside

## 2. Write `CLAUDE.md`

Take the block in [claude-md-block.md](./claude-md-block.md) and put it in
`CLAUDE.md` at the repo root, verbatim. Claude Code loads `CLAUDE.md`
automatically, which is the whole reason the instructions live there and not in
a file something has to be told to open.

- No `CLAUDE.md` → create it with the block.
- `CLAUDE.md` exists → append the block, leaving the rest of the file alone.
- The block's headings already exist → update them in place. Never append a
  second copy.

If `AGENTS.md` also exists, leave its contents alone and add one line so the
two don't drift:

```markdown See [CLAUDE.md](./CLAUDE.md) for spec and domain doc conventions.
```

## 3. Create `.scratch/`

Create the directory if it isn't there. Leave it empty — the skills that write
specs create the feature directories lazily. Add `.scratch` to the `.gitignore`
file in the repo root. Create one if necessary.

## 4. Done

Tell the user, in a few lines:

- Which files you created or edited
- That specs now live in `.scratch/<feature-slug>/`
- That they can edit `CLAUDE.md` directly — re-running this skill is only for
  starting over
