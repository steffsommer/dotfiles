---
name: review-branch
description: Adversarial review of the current branch's diff against the default branch, run in fresh sub-agent contexts that never saw the code being written.
disable-model-invocation: true
---

Review the current branch. The value of this skill comes from the reviewers having **no memory of authoring the code** — an author-context review defends its own choices. Preserve that isolation; it is the whole mechanism.

## 1. Find the base

The base is always the default branch — `main` if it exists, otherwise `master`:

```bash
for ref in main origin/main master origin/master; do
  git rev-parse --verify "$ref" >/dev/null 2>&1 && BASE=$ref && break
done
echo "$BASE"
```

Checking the remote refs matters: a clone that only ever tracked `origin/main` has no local `main`, and a naive check falls through to `master` and reviews against the wrong base — or nothing at all.

## 2. Pick the mode, collect the raw diff

Which mode you're in depends on whether HEAD is already the default branch:

```bash
git rev-parse --abbrev-ref HEAD          # current branch
git status --porcelain                   # working tree state
```

### On a feature branch — review the branch

```bash
git diff $(git merge-base $BASE HEAD)...HEAD
```

Review from the **merge-base**, not the branch tip. Diffing against the tip drags in everything that landed on the default branch since you forked, which you did not write and are not reviewing.

Add uncommitted changes on top if `git status --porcelain` is non-empty — a review that ignores the working tree reviews a state nobody is running.

### On the default branch — review the working tree only

There is no branch to compare, so the commit range is not the subject. Review **only what is uncommitted**:

```bash
git diff HEAD                            # tracked modifications
git status --porcelain                   # untracked files too
```

Read untracked files in full and include them. `git diff HEAD` does not show them, and a brand-new file is exactly the kind of thing worth reviewing.

Do **not** fall back to reviewing recent commits on the default branch. Those are already merged history; reviewing them is not what was asked and produces findings nobody can act on in this branch.

### Nothing to review

If `git status --porcelain` is empty while on the default branch, stop. Tell the user there is nothing to review and why — clean working tree on `$BASE`. Do not spawn reviewers, do not call `ReportFindings`, do not go looking for something else to review instead.

---

Pass reviewers the **raw diff**, never a summary of it. A reviewer given your description of the code is reviewing your description. This is the one place not to delegate the reading.

## 3. Dispatch reviewers in parallel

Spawn three sub-agents in a single message. Each gets the raw diff, the base, and permission to read any file in the repo for context — the diff alone hides callers, and most real defects live at the boundary between changed and unchanged code.

Frame each one as a skeptical reviewer who did **not** write this and assumes it is flawed. Give each a distinct lens so they don't triplicate the same nit:

1. **Correctness** — logic, edge cases, error paths, concurrency, data flow. What input makes this produce the wrong answer or throw?
2. **Integration** — contracts with existing code. Callers not updated, invariants broken elsewhere, assumptions that hold in the diff but not in the codebase around it.
3. **Tests** — does the test suite actually fail if the code is wrong? Assertions on implementation detail rather than behaviour, untested error paths, tests that pass vacuously.

Every finding must carry a **concrete failure scenario**: specific inputs or state → the wrong output, crash, or corruption that results. A finding that cannot produce one gets dropped by the reviewer before reporting. This is the filter that stops adversarial framing from inflating style opinions into "issues" — reviewers told the code is broken will find things that aren't, and the failure scenario is what separates the two.

Not findings: formatting, naming preference, "consider extracting", speculative future requirements. If the linter could catch it, it isn't a review finding.

## 4. Verify before reporting

Do not pass sub-agent findings straight through. For each one, open the actual file and confirm the failure scenario holds — the reviewers ran on a diff with limited context and some of what they report will be wrong.

Kill anything where the guard already exists elsewhere, the caller can't reach that state, or the scenario depends on the reviewer having misread the code. A review that reports three real defects is worth more than one that reports three real defects buried in nine imagined ones.

Mark what survives `CONFIRMED` if you verified the failure scenario in the code, `PLAUSIBLE` if it depends on runtime conditions you couldn't check.

## 5. Report

Call `ReportFindings` once, most severe first, with the verified findings. Empty array if nothing survived — that is a legitimate result, and a clean report from this process means more than a padded one.

Do not also print the findings as prose. After reporting, state what was covered so the user knows what wasn't: the base and commit range in branch mode, or "uncommitted changes only" plus the file list in working-tree mode.
