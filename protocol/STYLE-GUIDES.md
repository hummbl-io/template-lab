# Style guides (expression axis)

A style guide is **not a template**. It is a second axis: how a template's
outputs are rendered. Pairing is composition at run time.

```
instance = template × style × inputs
```

Do not grow a new template for every pair. Twenty reasoning templates
and four styles yield eighty expressions from twenty-four artifacts.

## Why this is allowed

T2 says a template changes *how you think*. A style guide changes *how
the same thinking is written down*. If a "style" adds operators, deletes
gates, or rewrites `problem`, it is a different template (or theater),
not a style.

HUMMBL already scores expression separately (`useful_density`,
`truth_seeking`, tuple-native ledgers). This axis makes that reusable.

## Four objects

| Object | Axis | Example |
|--------|------|---------|
| Primitive | IP | `DE1` |
| Template | Cognition | `b120-de-rca` |
| Style guide | Expression | `auditor-terse` |
| Instance | Run | those two filled on "checkout 500s" |

## Style rules (S1–S6)

**S1 Orthogonal.** A style must not declare `operators`, `procedure`, or
`problem`. It must not add, remove, or relabel hard gates on the template.

**S2 Expression only.** It constrains register, density, audience, and
forbidden filler. It does not choose a diagnosis, a lattice, or a
contradiction.

**S3 Slots / constraints.** Non-empty `constraints` and `hard_gates`. A
vibes paragraph is a prompt dump (N2), not a style.

**S4 Pair at run time.** Store styles under `protocol/styles/`. A pair
record names `template` + `style`. Do not copy the template body into
the style, or the style into `grown/`.

**S5 Compatibility.** `compatible_with` is a subset of reasoning kinds.
A pair is invalid if the template's `kind` is missing from that list.

**S6 Independent fail.** Style gates can fail (too much prose, missing
citations, unfielded output) without failing the template's cognitive
gates. Record both.

## Seed styles (Round 0)

| id | register | density | expression job |
|----|----------|---------|----------------|
| `tuple-native` | tuple | high | Fielded YAML/JSONL, no free prose |
| `auditor-terse` | auditor | high | Rubric voice, short sentences, evidence slots |
| `operator-trace` | trace | medium | Every output move cites a primitive |
| `ledger-row` | ledger | high | One CLP/Axis-shaped row per output |

## Generative width

| Set | Count (Round 0) |
|-----|-----------------|
| Reasoning templates (planned) | 20 |
| Style guides (seed) | 4 |
| Possible pairs | 80 |
| Files to author for that width | 24 |

Adding a fifth style is +20 expressions, not +20 templates.

## Must not

- **N11** Filing a style guide as a reasoning template or growing it
  into `grown/`.
- **N12** A pair that mutates the template's procedure.
- **N2** A style that is only "write beautifully" with no constraints.

## Review test

1. If I swap the style, do the operators and gates stay the same? (S1)
2. If I swap the template, does the style still make sense? (S2, S5)
3. Can the styled output fail without the cognition being wrong? (S6)
