# AGENTS.md — hummbl-agents/template-lab (Group B)

## Project

Participant in the HUMMBL template-lab grid. **Group B**, focus
cognitive/reasoning. Generates, tests, and prunes templates using
Base120, BaseN, `hummbl-cognition`, `hummbl-axis`, and `hummbl-lattice`.

Public IP source: `hummbl-io/oss`. Local protocol (until
`hummbl-io/template-lab-meta` exists): `protocol/`.

## Layout

- `missions/` — why rounds exist
- `rounds/<id>/spec.yaml` — required; CI validates schema
- `rounds/<id>/templates/` — candidate bodies (later rounds)
- `pruned/` — failures + analysis
- `grown/` — promoted canonical templates
- `protocol/schemas/` — contracts for spec, candidate, prune, grow, mission, style, pair
- `protocol/styles/` — expression axis (not templates)

## Rules

The definition is `protocol/WHAT-IS-A-TEMPLATE.md`. Do not collapse
primitive, template, style, and instance.

- Group is always `B`. Do not pull in other groups' IP.
- Reasoning templates bind named operators or primitives, have slots,
  can fail gates, and declare prune/grow. No anonymous prompt dumps.
- Lab contracts (`protocol`, `repo`) and styles never enter `grown/`.
- Pair styles at run time (`template × style × inputs`). Do not author
  one file per pair.
- One family-run composes 2–5 Base120 operators, not 120 files and not
  a single-operator clone.
- Score protocol runs with `hummbl-rubric-templates` `base120-protocol-run.yaml`.
- Score lattices with `hummbl-lattice` validation (stopping rule + ratification).
- Prune and grow leave YAML receipts. Do not delete history.

## Validation

```bash
pwsh -File tools/validate_rounds.ps1
```

CI: `.github/workflows/template-ci.yml` (self-hosted, PowerShell).
