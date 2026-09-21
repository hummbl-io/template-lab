# What is a template?

A **template** is a reusable cognitive form: it binds named Group B IP,
has slots to fill, runs a procedure that changes *how* you think, can
fail hard gates, and declares when to keep or kill it.

A **not-template** is anything that cannot be filled twice, cannot fail,
or tells you *what to do* instead of *how to think*.

This file is the contract. Schemas describe fields. These rules decide
whether a file is allowed into `rounds/*/templates/` or `grown/`.

## Four objects (do not collapse them)

| Object | What it is | Example |
|--------|------------|---------|
| **Primitive** | Atomic IP. Not reusable by itself as a lab candidate. | Base120 `DE1`, CLP `previous_hash`, Axis rung 2 |
| **Template** | Composition of primitives over empty slots, with gates | `b120-de-rca` |
| **Style guide** | Expression axis. How the same thinking is written. | `auditor-terse` |
| **Instance** | One filled run of template × style, with evidence | those two applied to "checkout 500s" |

`P1 First Principles` is a primitive. A YAML file that restates P1 is
still a primitive. A GitHub issue form is a **lab contract**, not a
reasoning template. A style guide is a second axis; see
`STYLE-GUIDES.md`. Pairing does not create a new template.

### Lab contract vs reasoning template vs style

| kind | Class | May enter `grown/` |
|------|-------|--------------------|
| `protocol`, `repo` | Lab contract | No |
| `style` | Expression axis | No |
| `family-run`, `lattice`, `cognition`, `axis`, `evaluation` | Reasoning template | Yes, if gates pass |

## Must (reasoning templates)

A candidate of a reasoning kind is a template only if every rule holds.

**T1 Binding.** It names Group B IP in `ip` and uses those names in
`procedure`. Allowed IP: `base120`, `basen`, `hummbl-cognition`,
`hummbl-axis`, `hummbl-lattice`, `hummbl-rubric-templates`. Anonymous
prose is not a template.

**T2 Transformation.** `problem` is a cognitive job (how to think), not
a domain instruction (what to do) and not a fact (what is true). The
lattice stopping rule applies to every reasoning kind, not only
lattices.

**T3 Slots.** `inputs` and `outputs` are named and unfilled. If every
field is already a concrete incident, repo, or person, the file is an
instance, not a template.

**T4 Repeatability.** Two different valid inputs must be able to produce
outputs of the same shape. If it only works for one story, it is a
one-off.

**T5 Gates.** `hard_gates` is a non-empty list of fatal checks. If
nothing can fail, the file is prose.

**T6 Disposition.** `prune_if` and `grow_if` are non-empty. If it cannot
be rejected, it is not in the experiment.

**T7 Evidence.** A run must leave a trace: CLP entry, Axis contradiction
id, lattice hash, or rubric score. Untraced application is protocol
theater.

**T8 Scope.** One cognitive job. Family-runs compose **2–5** Base120
operators, each cited in `procedure`. A 120-operator dump is a registry.
A single-operator restatement is a primitive. A product, MCP server, or
package is out of scope.

Kind-specific extras:

- `family-run` — `operators` required; every code appears in `procedure`.
- `lattice` — `stopping_rule` required.
- `evaluation` — `rubric` points at existing `hummbl-rubric-templates`
  or `hummbl-lattice` checks. Do not invent a second score language.

## Must not

These are **not templates**, even if they sit in a YAML file with an id.

**N1 Primitive clone.** Restating one operator/field/rung.

**N2 Prompt dump.** Canned text with no slots, no IP, no gates.

**N3 Domain SOP.** "Use CLT for mid-rise." "Bump the timeout to 30s."
Tells what to choose, not how to think.

**N4 One-off.** Analysis of a single incident, PR, or customer.

**N5 Filled instance.** Completing a template does not create a new
template. Store instances as evidence, not as candidates.

**N6 Registry / catalog.** The Base120 list of 120 models, a Domain120
inventory, or "one file per operator."

**N7 Theater.** Operator codes in `operators` but not applied in
`procedure`, or procedure that would be unchanged if the codes were
deleted.

**N8 Relabeling.** "First Principles, but for marketing." Domain-specific
lattice operators must add cognitive content, not a new noun on P1.

**N9 Other-group IP.** Governance kill switches, bus packaging, MCP
servers, NIST RMF forks — not Group B reasoning templates.

**N10 Lab contract in `grown/`.** Schemas, GitHub forms, and this rules
file never promote into `grown/`.

**N11 Style guide as template.** An expression axis is paired at run
time. It is not grown as a reasoning template. See `STYLE-GUIDES.md`.

**N12 Pair that mutates cognition.** A style that adds operators or
rewrites `procedure` is a different template, not a pair.

## Review test (human)

Ask, in order. First "no" means not a template.

1. Can I fill this twice, on two different problems, and compare the
   outputs? (T3, T4)
2. Does deleting the operator/primitive names change the procedure?
   (T1, N7)
3. Is the move "how to think" rather than "what to ship"? (T2, N3)
4. Can this fail a named gate? (T5)
5. Would we prune it, or are we keeping it because it looks official?
   (T6, N7)

## CI-checkable subset

`tools/validate_rounds.ps1` enforces T1 (ip + operator citation), T3,
T5, T6, T8 (2–5 operators, procedure length), lattice `stopping_rule`,
and evaluation `rubric` on:

- `rounds/*/templates/*.yaml` (must pass)
- `protocol/examples/yes/*.yaml` (must pass)
- `protocol/examples/no/*.yaml` (must fail)
- `protocol/styles/*.yaml` and pair records (see `STYLE-GUIDES.md`)

T2, T4, T7, N3, N8 still need a human or a later rubric run.
