---
name: worktree-first
description: >-
  Move the work into an isolated git worktree, created with the `wt` CLI,
  before changing any code. Use this at the very start of ANY task that will
  modify files in a git repo — implementing a feature, fixing a bug,
  refactoring, addressing review comments, working a Linear issue, picking up a
  PR (`pr:2020`) — even when the user never says the word "worktree". Also
  covers the wrap-up: commit, merge back with `wt merge`, or tear the worktree
  down. Skip it only for read-only work (questions, explanations, code review,
  investigation) and outside git repos.
---

# Worktree-first

Every code change gets its own worktree and branch. The main checkout stays
clean and reviewable, several Claude sessions can run at once without fighting
over one index, and an abandoned experiment is one `wt remove` away.

`wt` (worktrunk) owns creation, so worktrees land where the user's `wt` config
says (`.worktrees/<branch>`) and their post-switch hooks run: `.env` copied in,
zoxide updated.

**Never call `EnterWorktree` or `ExitWorktree`.** Those tools mark the session
as worktree-isolated, and an isolated session refuses any Bash command its
static parser cannot prove stays inside the worktree — heredocs, here-strings,
globbed command names, `env`/`xargs` wrappers. Drive `wt` from the terminal
instead and work against the worktree path, as below.

## 1. Decide

Isolate as soon as it's clear the task will write code. Stay put when:

- the request is read-only — a question, an explanation, an investigation, or
  reviewing someone else's code without touching it. Note that fetching PR or
  review feedback *in order to act on it* is code-change work: isolate first,
  then read the comments from inside the worktree;
- the user asked to work in place ("just fix it here", "no branch");
- you're not in a git repo, or the shell already sits inside a worktree;
- the main checkout already holds uncommitted work belonging to this task. It can't follow you across, so ask before moving.

Do this before your first edit. Reading and searching the main checkout first is
fine — but paths shift when you move, so don't build a map you'll have to redo.

## 2. Name the branch

The name is what the user reads in `wt list` and `git branch` for days, so make
it say what the work is: `<type>/<ID>-<kebab-summary>`, type drawn from
`feat | fix | refactor | chore | docs | test`.

Include the tracker ID when it's cheap to know — the user mentioned it, it's in
the prompt, or a Linear lookup on an issue they named turns it up. Don't hunt
for one.

```
fix/ENG-1234-nil-deref-agent-loop
feat/ENG-987-webhook-retry-backoff
refactor/split-call-router            # no ticket known
fix/b-2020                            # bug/PR number is all there is
```

Two constraints: each `/`-separated segment accepts only letters, digits, dots,
underscores and dashes (64 chars total), so `#` is rejected — `fix/b#2020` has
to become `fix/b-2020`. And keep the summary to three to five words.

## 3. Create the worktree and move the shell into it

One `wt switch` in the terminal, then one plain `cd`:

```bash
wt switch --create fix/ENG-1234-nil-deref-agent-loop --no-cd --format json -y 2>/dev/null | jq -r .path
```

```bash
cd <that path>
```

Same shape for an existing branch or PR (`wt switch pr:2020 ...`,
`wt switch some/branch ...`) and for stacking on the current branch rather than
the default one (`wt switch --create x --base @ ...`) — only the first argument
changes.

Why those flags: `--format json` puts `{action, branch, path, created_branch,
base_branch}` on stdout while wt's human output goes to stderr; `--no-cd`
because wt cannot move this session's shell, you do that yourself; `-y` so wt
never blocks on a prompt.

Keep the absolute worktree path in mind for the rest of the task. The Bash tool
keeps its working directory between calls, so the `cd` holds — but run it as its
own command, never glued to another with `&&`. Read, Edit and Write take
absolute paths under the worktree path, not paths relative to the main checkout.

When creation fails, say so and keep working in the main checkout — don't
half-move and leave the user guessing where the code is.

## 4. Work

Check once that you're where you think you are (`pwd`,
`git rev-parse --show-toplevel`, `git branch --show-current`), then work
normally. Commit inside the worktree as you go, and verify — build, tests,
lint — before considering it done.

## 5. Wrap up

Order matters: `wt merge` deletes the worktree, so `cd` out of it *before*
merging or the shell's directory vanishes underneath you.

For your own new branch, once the work is complete and verification actually
passed:

1. commit everything in the worktree;
2. `cd` back to the main checkout;
3. `wt -C "<worktree_path>" merge -y --format json` — squashes, rebases onto the
   default branch, fast-forwards it, removes the worktree;
4. report the branch and what landed.

Skip the merge and just report the branch when verification didn't pass or
couldn't run, when the work is unfinished, or when the user wants a PR — then
push and `gh pr create` instead. A branch that came from `pr:N` or from someone
else is never merged locally: commit and push to that branch. Nothing gets
pushed to a remote unless the user asked for it.

Abandoning the work: `cd` back to the main checkout, then
`wt -C "<worktree_path>" remove -y`, which deletes the branch if it's merged and
keeps it if it isn't. Ask the user first when the worktree still holds changes
that would be lost.
