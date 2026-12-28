# Contributing

**English** · [简体中文](CONTRIBUTING.zh-CN.md)

## Ground rules

- Read `docs/adr/` and `docs/HISTORY.md` before adding anything. If a
  decision changes, write a new ADR; do not edit history.
- A layer never reads the file format of the layer above it.
- Every on-disk structure carries a checksum; the test flips a bit to
  prove the checksum catches it.
- Code comments are in English. A comment restates the invariant next to
  the code that maintains it.
- A change to a public function updates its contract, manual section and
  tests in the same change.

## Workflow

1. Open an issue naming the milestone in `docs/ROADMAP.md`.
2. Branch from `main`. Add the layer, its tests and its manual section.
3. Run `raco test -p ledger` and `racket scripts/fmt-check.rkt`.
4. Open a pull request. CI must pass before merge.

## Reports

Include the Racket version, the operation, the page or log bytes involved
and the full error message.
