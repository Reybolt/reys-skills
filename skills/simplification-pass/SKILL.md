---
name: simplification-pass
description: Use when code has just been written or changed and before the work is reported as done, to check the diff for code and tests that can be removed.
---

# Simplification Pass

> Credit: adapted from a prompt Mitchell Hashimoto (HashiCorp co-founder) uses
> with his coding agents. The wording here is mine, not his.

## Overview

After the code is written, read the whole diff once more and look for
simplifications. A simplification leaves less code than before with the same
behavior. There may be none. If so, say so and stop.

## When to Use

- After finishing a coding task, before reporting it done or opening a PR.
- When asked to simplify, trim or tidy a diff.

Not a bug hunt and not a redesign. Only code this change added or modified is
in scope.

## What to look for

- **Overdefensive code.** A nil, type or range check on a value the caller or
  an earlier line already guarantees. A validation that repeats one done
  upstream. A guard against a failure that would produce an acceptable error
  further down anyway. A try/catch that only rethrows or logs.
- **Overgeneralised functions.** Parameters, options or type parameters that
  have one value across every caller. An interface with one implementation. A
  config knob nothing sets.
- **One-use helpers.** A small function called from one place that reads as
  well inline. A wrapper that only forwards its arguments.
- **Low-value tests.** A test that repeats another test's coverage. A test of
  the language, the framework or a mock. A test that restates the
  implementation line by line. A case that cannot fail for a reason a user
  would care about.

## Process

1. Read the full diff against the base branch, including uncommitted changes.
2. For each candidate, confirm the claim that makes it removable: find the
   upstream check, count the callers, find the test that already covers the
   case. Do not remove on a guess.
3. Apply the simplifications that hold. Keep behavior the same.
4. Run the tests and the linter.
5. Report what was removed and why, with the net line change. If nothing
   qualified, say "no simplifications found" and nothing more.

If the work is a stack of unpushed commits, fold each simplification into the
commit that introduced the code. Otherwise add one commit for the pass.

## Common mistakes

| Mistake | Fix |
|---|---|
| Inventing changes so the pass has a result | "None found" is a valid result. |
| A "simplification" that adds code, such as a new abstraction | It must be a net reduction. Drop it. |
| Removing a check at a trust boundary (user input, network, file contents) | Keep it. Only remove checks the code itself already guarantees. |
| Deleting the only test of a behavior because it looks trivial | Remove a test only when another one covers the same failure. |
| Tidying code the change did not touch | Stay inside the diff. Mention the rest instead. |
