# Remediating biased research notes

Use when an existing research document is described as biased, one-sided,
cherry-picked, or advocating a conclusion. This is a rewrite of an artifact,
not a new research question: the source of truth is still the owning project's
docs/source/spec, and the deliverable is the corrected file in place.

## Bias taxonomy to put in the worker brief

- Predetermined winner: a ranked shortlist or "best" verdict with no stated
  priorities or counter-evidence.
- Selective sourcing: only sources favouring the preferred option; missing
  or stale citations for its limitations.
- Asymmetric tradeoffs: limitations of the favoured option minimised,
  alternatives described only by what they lack.
- Provenance blur: engineering judgments labelled as sourced fact, or sourced
  facts presented as the author's recommendation.
- Uneven scepticism: "open item" or "no public source" attached to
  alternatives while equivalent gaps in the favoured option go unmentioned.

## Worker brief template

> Read <path> in full. Treat bias as [taxonomy above]. Re-fetch every cited
> primary source and verify version-sensitive claims against the owning
> tag/header; correct, remove, or explicitly flag anything unverifiable —
> never invent a source. Rewrite in place: label "Source fact" vs "Reasoning
> for this repo", restore symmetric strengths and limitations for every
> option, replace ranked advocacy with conditional guidance tied to stated
> priorities, and add a "Bias corrections applied" section listing concrete
> changes. Edit only <path>; do not commit. Report changed claims, corrected
> URLs, and anything left [unverified].

One worker per file. Give each an exclusive path so concurrent writes cannot
collide; keep separate citation ledgers unless the outputs are being merged.

## Verification probe

Run after workers finish. It catches dangling ids and orphan Sources entries,
including suffixed ids such as `[18a]` that a numeric-only check misses:

```bash
python3 - <<'PY'
import re, pathlib
for path in pathlib.Path('docs/research').glob('*.md'):
    body, _, sources = path.read_text().partition('## Sources')
    cited = set(re.findall(r'\[(\d+[a-z]?)\]', body))
    listed = set(re.findall(r'^\[(\d+[a-z]?)\]\s+', sources, re.M))
    print(path, 'dangling:', sorted(cited-listed), 'orphans:', sorted(listed-cited))
PY
```

Dangling ids are defects; orphans are usually harmless but should be reported.
Also check `git status --short` for ledger files or scratch artifacts left by
workers.

## Pitfalls

- Do not send a vague "remove the bias" instruction: without the taxonomy the
  worker will only soften adjectives and keep the same conclusion.
- Do not let one worker edit several files in a fan-out; a later write can
  clobber an earlier one and the summary will still say success.
- Do not accept a worker's "verified sources" at face value; re-check the
  artifact, not the claim.
- Do not merge per-file citation ledgers into one numbering scheme; ids are
  ledger identities and will collide.
