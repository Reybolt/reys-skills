---
name: github-status
description: Use when the user wants their GitHub profile status set to busy (optionally for a time frame such as "for 2 hours" or "until 3pm"), cleared, or shown.
---

# GitHub Status

## Overview

Sets the logged-in `gh` account's GitHub status to busy, clears it, or shows it.
All the work is in `status.sh`, next to this file: **one command in, one line
out**, so a run costs very few tokens.

## When to Use

- "Set me busy on GitHub until 3pm", "busy for 2 hours", "mark me as busy".
- "Clear my GitHub status", "what's my GitHub status?".

Not for Slack or calendar status, and not for the state of a repo, issue or
pull request.

## Requirements

- The [GitHub CLI](https://cli.github.com/) (`gh`), logged in.
- The `user` scope on its token, which `gh auth login` does not grant by
  default. The user adds it once, in a browser:
  `gh auth refresh -h github.com -s user`
- bash on macOS or Linux.

## Run

Run one command and relay its one-line output. Do nothing else: no `gh auth`
checks, no reading the script, no follow-up `show`.

```sh
${CLAUDE_SKILL_DIR}/status.sh busy --for 2h            # 90m, 2h, 1d
${CLAUDE_SKILL_DIR}/status.sh busy --until 17:00       # local time; a passed time means tomorrow
${CLAUDE_SKILL_DIR}/status.sh busy --until "2030-01-15 12:30" --message "In a workshop"
${CLAUDE_SKILL_DIR}/status.sh busy                     # no expiry
${CLAUDE_SKILL_DIR}/status.sh clear
${CLAUDE_SKILL_DIR}/status.sh show
```

- Defaults: message `Busy`, emoji `:no_entry:`. Override with `--message` and
  `--emoji :code:`.
- Convert the user's wording to `--for` or `--until` yourself ("until 3pm" →
  `--until 15:00`). With no time frame given, set it with no expiry.
- Add `--dry-run` to `busy` to print what would be set without changing
  anything.
- GitHub has no start time for a status. For a window that starts later,
  schedule the same command for the start time.

## Common mistakes

| Mistake | Fix |
|---|---|
| Checking `gh auth status` first, or running `show` afterwards to confirm | The script reports a missing scope itself and prints the resulting status. Run it once. |
| Retrying after a missing `user` scope error | Only the user can grant it. Pass on the `gh auth refresh` command and stop. |
| Passing "3pm" or "tomorrow 9am" to `--until` | It takes `HH:MM` or `"YYYY-MM-DD HH:MM"` in 24-hour local time. Convert first. |
| Setting a status now for a window that starts later | The status shows immediately. Schedule the command for the start time. |
| Setting it to test the skill | A status is public. Use `--dry-run`. |
