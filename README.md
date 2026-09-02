# hummbl-commons/template-lab

**Group**: D
**Focus**: domain/evaluation
**Primary IP**: hummbl-eval, Arcana, hummbl-rubric-templates, agent-eval-harness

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