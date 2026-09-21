# Group B local protocol

This directory is the working protocol for `hummbl-agents/template-lab`
until `hummbl-io/template-lab-meta` exists. The README still points at
that meta repo; treat these files as the executable contract for this
participant.

## Loop

```
mission  →  round spec  →  generate candidates
        →  test against rubrics / IP validators
        →  prune (failure analysis) or grow (canonical)
```

Directories in this repo:

| Path | Role |
|------|------|
| `missions/` | Why a round exists |
| `rounds/<id>/` | Spec + generated candidates for one round |
| `pruned/` | Failed templates and why |
| `grown/` | Promoted canonical templates |

## Unit of experiment

See `WHAT-IS-A-TEMPLATE.md`. A reasoning template is a reusable cognitive
form (named IP, slots, how-to-think procedure, gates, prune/grow). A
primitive, prompt dump, SOP, one-off, or lab contract is not a template
and must not enter `grown/`.

Schemas:

- `schemas/mission-brief.yaml`
- `schemas/round-spec.yaml`
- `schemas/candidate-template.yaml`
- `schemas/prune-report.yaml`
- `schemas/grow-receipt.yaml`
- `schemas/template-rules.yaml`
- `schemas/style-guide.yaml`
- `schemas/pair.yaml`

Style guides live in `styles/` and pair at run time with reasoning
templates. They are not templates. See `STYLE-GUIDES.md`.

## Promotion ladder

`planned → candidate → tested → pruned | grown`

Grown templates must pass the hard gates in the candidate schema and
leave a grow receipt. Pruned templates must leave a prune report so the
failure is reusable.

## Scoring

Round tests should reuse `hummbl-rubric-templates`
(`base120-protocol-run.yaml`) for protocol-run scoring and
`hummbl-lattice` ratification checks for Domain120 lattices. Do not
invent a second scoring language.
