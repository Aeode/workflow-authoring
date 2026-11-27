---
name: research
description: Use when a topic needs researching or existing research notes need correcting; delegates primary-source reading to a background agent and writes a cited Markdown note.
version: 1.2.0
author: Hermes Agent
license: MIT
metadata:
  hermes:
    tags: [Research, Sources, Reports, Delegation]
    related_skills: [grounded-citations, github]
---

# Research

## When to Use

- A topic, API or docs question needs primary-source investigation.
- Existing research notes are described as biased, one-sided or stale and must be corrected in place.
- Reading legwork should be delegated to a background agent while the orchestrator keeps working.

Spin up a **background agent** to do the research, so you keep working while it reads. Start it with a fresh context window.

Its job:

1. Investigate the question against **primary sources** (official docs, source code, specs, first-party APIs), not a secondary write-up of them. Follow every claim back to the source that owns it.
2. Write the findings to a single Markdown file, citing each claim's source.
3. Save it where the repo already keeps such notes; match the existing convention, and if there is none, put it somewhere sensible and say where.

## When the question is about the local machine

- Probe the live system yourself, read-only, while the agent reads upstream sources. Capture exact values, units, modes and supported ranges (current/min/max). Before recommending a writable control, compare its current value to its range — a control already at its limit is not an available lever, and saying so is part of the answer.
- Require the note to label claims as "Source fact", "Verified on this box", and "Reasoning for this repo" so upstream guarantees never blur into local observations or design choices. This applies to a new research note too, not only bias remediations.
- For a numbered-citation note, use the `grounded-citations` ledger: hand the agent a dedicated `--ledger <path>` and require a `verify` run in its handoff. The flag belongs before the subcommand.

## Verify a delegated note before relaying it

Confirm the artifact exists, re-run the citation-ledger `verify` with the same ledger path, syntax-check any embedded script (for shell, extract the block and run `bash -n`), spot-check one load-bearing claim against the fetched primary source, and check the working tree for stray files. An agent's "verify passed" is a claim, not proof.

## Fixing existing research that is biased or one-sided

When the request is to correct existing notes rather than research a new
question, run it as a remediation: keep the orchestrator to dispatching and
verification, and give each worker a fresh context.

1. Inventory the existing note files before editing anything. For several
   files, dispatch one background agent per file, assign each an exclusive
   target path, and tell it not to commit — parallel writers on one file
   overwrite each other.
2. Turn the complaint into a concrete bias taxonomy in every brief: a
   predetermined winner, selective or stale sources, asymmetric tradeoffs,
   engineering judgments written as sourced fact, and open items applied
   only to alternatives. "Fix the bias" alone is too vague to delegate.
3. Require each worker to re-fetch every cited primary source, check
   version-sensitive claims against the owning tag/header, label statements
   as "Source fact" versus "Reasoning for this repo", give every option
   both strengths and limitations, replace ranked recommendations with
   conditional guidance tied to stated priorities, and add a
   "Bias corrections applied" section listing what changed.
4. After the general verification above, diff inline citation tokens against
   the Sources block for dangling ids and scan for leftover advocacy phrasing.

For the brief template and the citation-consistency probe, see
`references/bias-remediation.md`.
