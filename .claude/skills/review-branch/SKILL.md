---
name: review-branch
description: >-
  Adversarial review of the current branch's diff against the default branch,
  run in fresh sub-agent contexts that never saw the code being written.
disable-model-invocation: true
---

Review the current branch. The value of this skill comes from the reviewers
having **no memory of authoring the code**, therefore you must spin up a 
subagent to perform this skill. The subagent should only get what the goal
of the work was. This can be done by either

- handing it the spec used *if there is one* — look in
  `.scratch/<feature-slug>/` for `spec.md` and the numbered specs (preferred)
- handing it a brief summary of the feature from context *if it is in context*

If there is neither, ask the user if they really want to continue with the
review as there is no clear goal.

## 1. Find the base

The base is always the default branch — `main` if it exists, otherwise
`master`:

```bash for ref in main origin/main master origin/master; do git rev-parse
--verify "$ref" >/dev/null 2>&1 && BASE=$ref && break done echo "$BASE" ```

Checking the remote refs matters: a clone that only ever tracked `origin/main`
has no local `main`, and a naive check falls through to `master` and reviews
against the wrong base — or nothing at all.

## 2. Pick the mode, collect the raw diff

Which mode you're in depends on whether HEAD is already the default branch:

```bash git rev-parse --abbrev-ref HEAD          # current branch git status
--porcelain                   # working tree state ```

### On a feature branch — review the branch

```bash git diff $(git merge-base $BASE HEAD)...HEAD ```

Review from the **merge-base**, not the branch tip. Diffing against the tip
drags in everything that landed on the default branch since you forked, which
you did not write and are not reviewing.

Add uncommitted changes on top if `git status --porcelain` is non-empty — a
review that ignores the working tree reviews a state nobody is running.

### On the default branch — review the working tree only

There is no branch to compare, so the commit range is not the subject. Review
**only what is uncommitted**:

```bash git diff HEAD                            # tracked modifications git
status --porcelain                   # untracked files too ```

Read untracked files in full and include them. `git diff HEAD` does not show
them, and a brand-new file is exactly the kind of thing worth reviewing.

Do **not** fall back to reviewing recent commits on the default branch. Those
are already merged history; reviewing them is not what was asked and produces
findings nobody can act on in this branch.

### Nothing to review

If `git status --porcelain` is empty while on the default branch, stop. Tell
the user there is nothing to review and why — clean working tree on `$BASE`. Do
not spawn reviewers, do not call `ReportFindings`, do not go looking for
something else to review instead.

---

Pass reviewers the **raw diff**, never a summary of it. A reviewer given your
description of the code is reviewing your description. This is the one place
not to delegate the reading.

## 3. Report

Call `ReportFindings` once, most severe first, with the verified findings.
Empty array if nothing survived — that is a legitimate result, and a clean
report from this process means more than a padded one.

Then print the findings in the format below — this skill's report is the
printed one, so the `ReportFindings` call and the prose report carry the same
findings. Do not paraphrase between the two.

After reporting, state what was covered so the user knows what wasn't: the base
and commit range in branch mode, or "uncommitted changes only" plus the file
list in working-tree mode.

## 4. Output format

Print an overview table first, then the findings themselves. The table exists
so the user can see the shape of the review before reading any of it — never
bury it below the findings.

### Overview table

Two columns, `Type` and `Count`. Emit **every** row, including the zero ones:
an absent row is ambiguous between "none found" and "not looked for", and the
zeros are half the signal in a clean review.

```markdown
| Type | Count |
| ---- | ----: |
| 🔒 Security | 1 |
| 🐛 Bugs | 3 |
| 🧩 Inconsistencies | 2 |
| ❓ Questions | 1 |
| 💡 Recommendations | 4 |
| **Total** | **11** |
```

Row order is fixed and is descending by how strongly the type should block a
merge. Keep it stable across runs so two reviews can be compared at a glance.

### Finding types

| Type | Emoji | What belongs here |
| ---- | ----- | ----------------- |
| Security | 🔒 | Exploitable weakness: injection, authz gap, leaked secret, unsafe deserialisation |
| Bugs | 🐛 | Code that is wrong — crashes, wrong output, races, unhandled cases |
| Inconsistencies | 🧩 | Contradicts the spec, the surrounding codebase's conventions, or another part of this same diff |
| Questions | ❓ | You cannot tell whether it is correct without knowing something only the author knows |
| Recommendations | 💡 | Correct as written, but could be simpler, faster, or clearer |

One type per finding — the most severe that applies. A security bug is 🔒, not
🐛.

### Findings

After the table, one section per type, in the same order as the table rows.
**Skip a type's section entirely when its count is zero** — the table already
reported the zero, and an empty heading is noise.

```markdown
## 🐛 Bugs

### B1 — Retry loop never terminates on 429

`src/client/retry.ts:88`

`backoff` is recomputed from `attempt` but `attempt` is only incremented in
the success path, so a persistently rate-limited request spins forever.

**Failure:** any 429 that outlives `maxDelay` — the request hangs instead of
surfacing the error, and the caller's timeout is the only thing that stops it.

**Fix:** increment `attempt` before the `continue`, and bail once it exceeds
`maxRetries`.
```

Per finding:

- **ID** — type letter (`S`/`B`/`I`/`Q`/`R`) plus a number, numbered from 1
  within each type. The user references these when replying ("fix B1 and B3"),
  so they must be short and unambiguous.
- **Heading** — the ID, an em dash, and a one-line claim. State the defect, not
  the topic: "Retry loop never terminates on 429", not "Retry handling".
- **Location** — `path:line` on its own line, in backticks, repo-relative.
- **Body** — one short paragraph on what is wrong.
- **Failure** — concrete input or state, and the wrong behaviour it produces.
  Required for 🔒 and 🐛. A finding you cannot write this line for is a 💡, and
  should be relabelled rather than dressed up.
- **Fix** — the smallest change that resolves it. Omit for ❓, which ends in a
  question instead.

Order findings within a section most severe first, matching the
`ReportFindings` ordering.

### Nothing found

Print the all-zero table and one line saying the review was clean, naming what
was covered. Do not pad a clean review with 💡 entries to make the table look
busy.
