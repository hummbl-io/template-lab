# hummbl-io/template-lab

**Group**: A
**Focus**: governance
**Primary IP**: HUAOMP, hummbl-doctrine, governance-tuple-reference

## Mission

This repo is a participant in the HUMMBL template-lab experiment grid. It
generates, tests, and prunes templates using the IP assigned to its group.

See `hummbl-io/template-lab-meta/protocol/` for the experiment design.

## Structure

- `missions/` - mission tracking
- `rounds/` - per-round outputs
- `pruned/` - pruned templates + failure analysis
- `grown/` - promoted canonical templates

## CI

Templates are validated on push via `.github/workflows/template-ci.yml`.