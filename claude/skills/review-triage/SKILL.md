---
name: review-triage
description: >-
  Triage the review comments on a pull request: re-read the branch as it is
  now, give every finding a VALID / ALREADY-FIXED / NOT-APPLICABLE verdict with
  file:line evidence, then fix only the valid ones. Use when the user says
  "address the review comments", "triage the findings on this PR", "are these
  review comments real", "fix the CodeRabbit comments", "check the review on
  2109", or pastes a list of review findings for a branch. Covers the stale
  cross-repo read guard and the verdict table the user wants before any fix
  lands.
---

# Triage a review

Review findings go stale. A comment written two days ago can describe code that
no longer exists, or code in another repo that has since changed. Judge every
finding against the branch as it is right now, and show the evidence.

## 1. Refresh the state first

Run `git fetch` and check out the branch the review is on. Read the current
contents of every file a finding names. Never judge a finding from memory, from
the diff in the review, or from a file you read earlier in the session. For a
finding that spans repos, re-read the other repo too, at its current HEAD.

## 2. Give every finding a verdict

Produce the table before you change any code, and wait for the user to read it.

| # | Finding | Verdict | Evidence |
|---|---------|---------|----------|

The verdict is one of:

- VALID: the defect is in the branch as it stands.
- ALREADY-FIXED: a later commit fixed it. Cite the commit.
- NOT-APPLICABLE: the finding misreads the code, or it describes a file or a
  repo that changed. Say which.

Every row carries a `file:line` citation from the file you just read. A row
without a citation is not a verdict, it is a guess.

## 3. Fix only the VALID rows

Where the finding is a behavioral bug, write the failing test first and show it
red before the fix. The `repro-test-first` skill covers the layer choice and the
Go rules. A finding about style or clarity needs no test.

Leave the ALREADY-FIXED and NOT-APPLICABLE rows alone. Do not fix a finding you
called not applicable to be safe.

## 4. Land it

Commit the fixes, rebase onto the updated remote branch, and push. Keep the
work on the one branch the review is on. The `ship-pr` skill covers the commit
split and the push.

Write the reply to each reviewer, but do not post it. The user decides when a
comment is sent.
