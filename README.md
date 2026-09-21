# hummbl-agents/template-lab

**Group**: B
**Focus**: cognitive/reasoning
**Primary IP**: Base120, BaseN, hummbl-cognition, hummbl-axis, hummbl-lattice

## Mission

This repo is a participant in the HUMMBL template-lab experiment grid. It
generates, tests, and prunes templates using the IP assigned to its group.

See `hummbl-io/template-lab-meta/protocol/` for the experiment design.

## Structure

- `missions/` - mission tracking
- `rounds/` - per-round outputs (`spec.yaml` required)
- `pruned/` - pruned templates + failure analysis
- `grown/` - promoted canonical templates
- `protocol/` - local experiment contract (stand-in for `template-lab-meta`)

See `missions/001-group-b-template-coverage.md` for the catalog of
templates this group still needs to author.

See `protocol/WHAT-IS-A-TEMPLATE.md` for the rules that distinguish a
template from a primitive, prompt, SOP, or one-off.

See `protocol/STYLE-GUIDES.md` for pairing templates with an expression
axis. That pairing is generative; it does not multiply template files.

## CI

Templates are validated on push via `.github/workflows/template-ci.yml`.
Run the same check locally:

```bash
pwsh -File tools/validate_rounds.ps1
```