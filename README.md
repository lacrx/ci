# lacrx/ci

Reusable GitHub Actions workflows for the lacrx repositories. The steps live here once, and
each repository keeps a caller of a few lines. A change to how CI works is then one pull
request here instead of one per repository.

| Workflow | Check name in the caller | What it runs |
|---|---|---|
| `spec-gate.yml` | `spec-gate / check` | `lacrx/spec-check` on the pull request body and commits |
| `python.yml` | `python / test` | `compileall`, then the caller's test command after `pip install` |
| `kb-docs.yml` | `kb-docs / validate` | article and skill validators, index drift, `pytest tests/` |

## Calling them

```yaml
name: CI
on:
  pull_request:
    types: [opened, synchronize, reopened, edited, ready_for_review]
  push:
    branches: [main]
permissions:
  contents: read
  pull-requests: read
jobs:
  spec-gate:
    uses: lacrx/ci/.github/workflows/spec-gate.yml@main
  python:
    uses: lacrx/ci/.github/workflows/python.yml@main
    with:
      install: pyyaml
      test: python -m unittest discover -s tests
```

`edited` is in the trigger list for the spec gate: the pull request body is the record it
checks, so an edited body has to be graded again. The spec gate skips itself on `push`.

## Rules for changing this repository

- **Callers use `@main`.** Every repository picks up a merge here on its next run. A change
  that would break an existing caller gets a new workflow file instead.
- **Third-party actions are pinned to a commit sha**, with the tag in a comment.
  `scripts/check-pins.sh` enforces it in `self-test.yml`.
- `self-test.yml` lints every workflow with actionlint and calls each reusable workflow on a
  fixture, so a broken workflow fails here before it reaches a consumer.
- Which repository calls which workflow is recorded in `ship-deploy.json` (`ci` field) in the
  vault. `ci-drift` compares that against each repository and raises an alert on a mismatch.

Design and rationale: vault `claude-brain/specs/2026-12-02-central-ci.md`.
