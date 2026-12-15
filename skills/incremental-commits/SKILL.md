---
name: incremental-commits
description: Use when writing or changing code that will be committed, or when splitting finished work into commits, so the result is a stack of reviewable commits instead of one large commit or many tiny ones.
---

# Incremental Commits

> Credit: adapted from a prompt Mitchell Hashimoto (HashiCorp co-founder) uses
> with his coding agents. The wording here is mine, not his.

## Overview

Break the work into commits that build on each other. Each commit ships one
increment that a reviewer can read, understand and approve by itself.

## When to Use

- Any coding task that ends in commits: a feature, a fix, a refactor.
- Work that already exists as one large uncommitted change and needs splitting.

Not for a change that is one increment already. A 20-line fix is one commit.
Do not split it to look thorough.

## What a good commit looks like

- **It makes one point.** A reviewer can say what it does in one sentence
  without "and".
- **It stands alone.** The code builds and the tests pass at that commit, with
  no dependence on a later one.
- **It carries its own tests.** Tests land with the behavior they cover, not in
  a trailing "add tests" commit.
- **It is worth a review.** It moves the work forward by a step someone could
  ship or reject.

## Size

| Too small | Too large |
|---|---|
| A rename, a moved import, or a typo fix alone | Refactor and behavior change together |
| A helper with no caller yet | Several features or layers in one commit |
| A fix for a mistake made two commits earlier | A diff nobody can review in one sitting |

Fold a too-small change into the commit it belongs to. Split a too-large one
where the "and" falls.

## Process

1. **Plan the sequence before writing code.** List the commits in order, one
   line each. Put changes that keep behavior the same (moves, renames,
   extractions) ahead of the behavior change that needs them.
2. **Build one commit at a time.** Write the increment, run the build and the
   tests, then commit. Start the next one on top.
3. **Fix earlier commits in place.** If a later step shows a mistake in an
   earlier unpushed commit, amend or fix up that commit. Do not add a
   "fix previous commit" commit.
4. **Write the message for the reviewer.** The subject says what the commit
   does. The body says why, and names anything deliberately left for a later
   commit.
5. **Report the stack.** List the commits in order with one line each.

If the work is already written as one change, do step 1 against the finished
diff, then stage and commit it in that order, file by file or hunk by hunk.
Check that each commit builds before moving on.

Follow the repo's and the user's rules on committing and pushing. This skill
shapes the commits. It does not grant permission to push.

## Common mistakes

| Mistake | Fix |
|---|---|
| One commit per file | Group by increment. One increment often touches several files. |
| A commit that breaks the build until the next one lands | Reorder or merge so each commit passes by itself. |
| "WIP", "address feedback" or "fix tests" commits left in the stack | Fold each into the commit it corrects. |
| Splitting a small change to produce more commits | One increment is one commit. |
| Rewriting commits that are already pushed and under review | Ask first. Add a new commit unless told to rewrite. |
