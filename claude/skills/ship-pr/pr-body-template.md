# Worked PR body

A filled-in example of the skeleton in `SKILL.md` §5, for a two-commit latency
fix. Copy the shape, not the words. Everything below the line is the body.

The body is 8 lines. It gives the symptom and the cause. It does not list the
commits, the tests or the files, because the reader sees those in the PR.

---

## What?

On a RAG turn the caller waits in silence for 1.20s before the lead-in plays.
The lead-in now plays while the lookup still runs.

## Why?

The code waited for the complete tool call to stream.
`firstCompleteStringField` (`pkg/llm/stream.go:212`) reports the lead-in as
soon as its closing quote arrives, so the caller hears it earlier.

Refs: [ENG-6686](https://linear.app/synthflow/issue/ENG-6686)
