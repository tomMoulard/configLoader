---
name: prod-forensics
description: >-
  Investigate a production incident or verify a rollout end to end: pre-flight
  the auth and the cluster context, pull logs, traces and metrics in parallel,
  correlate every hop against the deploy timeline, then land a RED test and the
  fix on a branch with a written incident report. Use for "why did this break in
  prod", "investigate this incident", "did 2.32 land everywhere", "is the error
  rate up since the deploy", "what changed between these versions", or a pasted
  alert that needs a root cause. For one voice call with a UUID, use
  `call-forensics` instead; this skill covers the wider incident and the rollout
  check.
---

# Production forensics

An incident investigation that ends in evidence, not in a story. Every claim
carries the output that supports it. The deliverables are one incident report
and one branch that holds the failing test and the fix.

Stay out of a worktree while you read. The moment you write code, enter one
(`worktree-first`).

Set `SP` to the session scratchpad directory. Log dumps are megabytes and never
go to stdout.

## 1. Pre-flight, before anything else

Check all three, and report the result as a line each:

```bash
gcloud auth list --filter=status:ACTIVE --format='value(account)'
gcloud auth application-default print-access-token >/dev/null 2>&1 && echo 'adc ok' || echo 'adc stale'
kubectl config current-context
command -v dash0 gcloud kubectl
```

If the Application Default Credentials are stale, stop and tell the user to run
`! gcloud auth application-default login` in the prompt. Do not start an
investigation you cannot finish. The session start hook already prints this
state, so read it before you run anything.

Clusters and log projects are listed in the session environment. The legacy
cluster `gke_fine-tuner-386314_us-east1_synthflow-prod` still carries most
production traffic, so check it first when the region is unknown. Honeycomb is
retired; use dash0 and Grafana.

## 2. Fetch in parallel, read code while you wait

Start every log pull, trace query and metric query as a background job at once,
each writing into `$SP`. Then read the code path while they run. Do not sit in a
polling loop. Wait for the jobs with one blocking wait, not with repeated
checks.

## 3. Correlate

Build one table of the request path. One row per hop:

| Hop | Latency | Outcome | Matches the code? |
|-----|---------|---------|-------------------|

Join it against the Prometheus metrics for the same window and against the
deploy timeline: which version was serving, and when did it roll out. A metric
that moves at the same minute as a deploy is a lead, not a conclusion.

## 4. Hypothesis discipline

Write every finding in three parts:

- **Hypothesis**: the one sentence claim.
- **Evidence**: the command and the output that supports it, pasted.
- **Confidence**: high, medium or low, and what would raise it.

Never assert a fact you have not shown output for. Mark any statement that
rests on a cross-repo file you read earlier as possibly stale, and re-read the
file before you promote it to evidence.

## 5. Reproduce, then fix

Turn the leading hypothesis into a failing test in the repo that owns the
defect. Show it RED first, then write the fix and show it GREEN. The
`repro-test-first` skill covers the layer choice, the fakes and the Go rules,
and it keeps the test and the fix as two commits.

## 6. Rollout verify mode

Given a version instead of an incident, answer four questions with output:

1. Which image tag is each cluster actually running?
2. Are the pods healthy, and did any restart after the rollout?
3. What is the error rate against the previous version, over the same window
   length before and after?
4. What is the p50 and p95 latency delta?

Report a per-cluster table. A cluster you did not check is reported as not
checked, never as healthy.

## 7. Deliverables

- An incident report in `$SP`: timeline, hop table, hypotheses with evidence,
  root cause, fix, and what you did not verify.
- One branch with the RED test commit and the fix commit. One branch, one pull
  request (`ship-pr`).

Draft any Slack or Linear update, and show it to the user. Do not post it.
