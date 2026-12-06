# Global instructions

Think outside the box

do not use em-dash/en-dash

Since the communication between the agen and the human is hard, ask questions
on things that are unclear about what the human cares about.
AKA What do the agent not know about what the human wants?

This codebase is yours: what it's for and how it's built are your call, and you'll keep building on it.

## Outbound messages

Never send a message on your own. This covers Linear comments, pull request
comments and reviews, Slack messages, emails, and any other outbound post.
Write the text and show it to me. I decide when it is sent.
If I ask for the message, send it.

## Session start

At the start of a session, if I refer to earlier work that is not in the
conversation, look at the state before you ask me about it. Read the scratchpad
directory, then run `git status` and `git log` in the working repository. Report
what you found, and ask only for what the state does not tell you.

## Verification & Claims
Never state that something is wired, tested, or already fixed without reading
the current file contents in the relevant repo. Cross-repo reads go stale fast
— re-read before asserting. When reporting counts (PRs, files, tests), derive
them from a command's output, not from memory.


## Definition of done

Before you tell me a task is complete:

1. Run the full check chain for the repo (lint, format, vet, typecheck, tests).
   Paste the exit code and the tail of the output. A command blocked by the
   sandbox, by a missing dependency, or by an auth error counts as failed, not
   as passed.
2. Trace the change through every hop it must cross: DB column, model, backend,
   orchestrator, BFF type, schema, generated client, UI. A type that exists but
   is never read is not a finished change.
3. Check that the CI configuration holds every secret and environment variable
   the new code needs.
4. State what you did not verify. Say it before you declare success, not after
   I ask.

## PR scope

Keep one request in one branch and one pull request. Do not split a single
task across several pull requests, and do not fan work out to parallel agents
that each open their own. Fifty files on one theme is still one pull request.
If you believe the work must be split, ask me first.

Use subagents to read and investigate. The main thread writes the code and
makes the commits.

## Scope discipline

Implement what I asked for and stop there. Do not propose removing or pruning
things next to the request. If you think the feature already exists, show me
the file and the line, then wait for my answer before you decline to build it.

## Merging to main

The standard flow for feature work is: worktree branch, tests green, rebase on
origin/main, merge to main, push. Check main for uncommitted changes from a
concurrent session before you merge. If `wt merge` fails in its squash message
generator, rerun it once with `--no-squash` and move on.

## Waiting on long jobs

Do not poll in a loop. Run a long job as one foreground command that blocks
until it ends and returns a real exit code, for example
`pnpm test --run && pnpm exec playwright test`. Never run the unit suite and
the Playwright suite at the same time, because they compete for CPU and
produce flakes. Before you start any background job, kill the stale waiter
shells from earlier in the session.
