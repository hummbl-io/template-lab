---
id: "001"
title: Group B template coverage
group: B
status: in_progress
ip:
  - base120
  - basen
  - hummbl-cognition
  - hummbl-axis
  - hummbl-lattice
  - hummbl-rubric-templates
hypothesis: >
  Group B can generate a small, testable set of cognitive templates that
  cover Base120 families, BaseN lattice promotion, Cognitive Ledger
  Protocol, and Axis contradiction selection — without cloning all 120
  operators or inventing a second scoring language.
success:
  - Local protocol schemas exist and CI validates round specs against them.
  - Round 0 inventories every template we need; later rounds author them.
  - Each authored template binds named IP (operators or primitives).
  - Grow and prune leave receipts, not silent deletes.
non_goals:
  - Authoring all 120 Base120 operators as separate templates.
  - Standing up the missing hummbl-io/template-lab-meta repo.
  - Governance, bus, or MCP packaging work (other groups / packages).
blocked_on:
  - hummbl-io/template-lab-meta is 404; local protocol/ is the stand-in.
---

# Mission 001 — Group B template coverage

## Review

This repo is a Group B participant in the HUMMBL template-lab grid.
Focus is **cognitive / reasoning**. Assigned IP: Base120, BaseN,
`hummbl-cognition`, `hummbl-axis`, `hummbl-lattice`.

What is here today:

- Seed layout: `missions/`, `rounds/`, `pruned/`, `grown/` (empty).
- CI (`.github/workflows/template-ci.yml`) only checks that each
  `rounds/*/` directory has a `spec.yaml`.
- No candidate schema, no missions, no GitHub issue/PR templates.
- README points at `hummbl-io/template-lab-meta/protocol/`, which is
  not a public repo (HTTP 404). Public IP lives in `hummbl-io/oss`.

What "template" means here is defined in
`protocol/WHAT-IS-A-TEMPLATE.md`. Short version: a reusable cognitive
form (named IP, slots, how-to-think procedure, gates, prune/grow). Not
a marketing block, not a 120-file operator dump, not a GitHub form.

## Gaps

1. **Protocol** — no spec for rounds, candidates, prune reports, or grow
   receipts. CI cannot tell a real round from an empty file named
   `spec.yaml`.
2. **Family coverage** — no Base120 family-run templates (P / IN / CO /
   DE / RE / SY).
3. **Lattice / BaseN** — no Domain120 seed, composition matrix, stopping
   rule, or severe-test protocol, even though `hummbl-lattice` already
   validates those.
4. **Cognition** — no CLP v1.1 ledger, contest, advisor-run, or boot
   intent templates.
5. **Axis** — no contradiction row, Atlas scan, ladder, or exit-condition
   templates.
6. **Evaluation** — `hummbl-rubric-templates` already has
   `base120-protocol-run.yaml`; this lab does not use it yet.
7. **Repo machinery** — no PR/issue templates for proposing, pruning, or
   growing candidates.

## Plan

### Round 0 (this change) — protocol bootstrap

Ship the local protocol, this mission, GitHub forms, and a `spec.yaml`
that lists every template we need as `planned`. Do not author the
reasoning bodies yet.

### Round 1 — family runs + core IP

Author one working template per Base120 family, plus the lattice,
cognition, and axis cores listed below. Bind named operators. Score
against `base120-protocol-run` hard gates.

### Round 2 — test

Run each candidate through hard gates and, for lattices, `hummbl-lattice
validate`. Record scores. Anything that is protocol theater (named
operators, no transformation) fails `truth_seeking` and is pruned.

### Round 3 — prune or grow

Promote passing templates into `grown/` with a receipt. Move failures
to `pruned/` with reuse notes. Do not grow a template that does not
change how someone thinks.

## Catalog — templates we need

Status in Round 0 is `planned` unless noted.

### Protocol (lab machinery)

| id | kind | purpose |
|----|------|---------|
| `round-spec` | protocol | Contract for `rounds/*/spec.yaml` |
| `candidate-template` | protocol | Contract for one reasoning artifact |
| `prune-report` | protocol | Failure analysis that later rounds can reuse |
| `grow-receipt` | protocol | Promotion evidence into `grown/` |
| `mission-brief` | protocol | Why a set of rounds exists |
| `template-definition` | protocol | Rules for template vs not-a-template |
| `style-axis` | protocol | Template × style pairing |

These are **authored in Round 0** under `protocol/` (status `tested`,
not `grown` — `grown/` is for canonical reasoning templates).

### Repo (how humans and agents file work)

| id | kind | purpose |
|----|------|---------|
| `github-pr` | repo | PR body for template changes |
| `github-issue-candidate` | repo | Propose a new candidate |
| `github-issue-prune` | repo | Request a prune with gates |

Authored in Round 0 as `.github/` templates.

### Family runs (Base120 — one per family, not 120 files)

| id | operators | problem |
|----|-----------|---------|
| `b120-p-frame` | P1, P6, P15 | Frame the problem before acting |
| `b120-in-premortem` | IN2, IN12, IN18 | Invert: how this already failed |
| `b120-co-compose` | CO3, CO9, CO11 | Assemble parts without false synergy |
| `b120-de-rca` | DE1, DE11, DE13 | Separate root cause from symptoms |
| `b120-re-loop` | RE1, RE2, RE20 | Install a learning loop with stop rules |
| `b120-sy-leverage` | SY1, SY2, SY10 | Find leverage inside a bounded system |

### Lattice / BaseN

| id | ip | purpose |
|----|----|---------|
| `basen-lattice-seed` | basen, hummbl-lattice | Generate a Domain120 candidate lattice |
| `basen-composition-matrix` | hummbl-lattice | 6×6 family-pair admissibility |
| `basen-stopping-rule` | hummbl-lattice | Rater sheet: how-to-think vs what-to-do |
| `basen-severe-tests` | hummbl-lattice | Flat-bag, kappa, adversarial-null protocol |

### Cognition (CLP / Open Brain)

| id | ip | purpose |
|----|----|---------|
| `clp-ledger-entry` | hummbl-cognition | CLP v1.1 append-only entry (hash, valid_time) |
| `clp-contest` | hummbl-cognition | Belief-DAG contest of a prior entry |
| `cognition-advisor-run` | hummbl-cognition, base120 | Lattice advisor recommendation + evidence |
| `cognition-boot-intent` | hummbl-cognition | Session `intent.md` + boot context |

### Axis (contradiction ladder)

| id | ip | purpose |
|----|----|---------|
| `axis-contradiction` | hummbl-axis | One P0–P3 contradiction row |
| `axis-atlas-scan` | hummbl-axis | Full Atlas → Axis scan cycle |
| `axis-ladder` | hummbl-axis | Rungs 0–7 before writing new code |
| `axis-exit` | hummbl-axis | Stuck (3 unchanged) vs healthy (0 new × 3) |

### Evaluation

| id | ip | purpose |
|----|----|---------|
| `eval-protocol-run` | hummbl-rubric-templates | Score a family-run with Base120 protocol rubric |
| `eval-lattice-ratification` | hummbl-lattice | The 11 ratification checks, as a template |

### Style guides (expression axis — not templates)

| id | register | purpose |
|----|----------|---------|
| `tuple-native` | tuple | Fielded YAML/JSONL, no free prose |
| `auditor-terse` | auditor | Rubric voice, short sentences |
| `operator-trace` | trace | Cite the primitive on every move |
| `ledger-row` | ledger | One CLP/Axis-shaped row |

Pair at run time: 20 reasoning templates × 4 styles = 80 expressions
from 24 artifacts. Do not grow one file per pair. See
`protocol/STYLE-GUIDES.md`.

## Hard rules for later rounds

Canonical rules: `protocol/WHAT-IS-A-TEMPLATE.md` (T1–T8, N1–N12) and
`protocol/STYLE-GUIDES.md` (S1–S6).

- Prefer reuse. `eval-protocol-run` wraps
  `packages/python/hummbl-rubric-templates/templates/base120-protocol-run.yaml`
  from `hummbl-io/oss`. Do not fork the rubric.
- Axis ladder before new machinery: running loop → YAGNI → in-repo →
  stdlib → platform → installed dep → one line → minimum code.
- Grown is canonical. Pruned keeps the autopsy.

## Out of scope for Group B

NIST AI RMF compliance rubrics, fleet coordination theater, MCP server
packaging, and the other template-lab groups' IP. Those already live in
`hummbl-rubric-templates` or other packages.
