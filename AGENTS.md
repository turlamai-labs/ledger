# Ledger maintainer agent contract

## Positioning

Ledger is a relational database in Racket written to be read: explicit
layers (pages, buffer pool, B+ tree, WAL, transactions) with a
`db`-compatible surface. Each layer owns a written invariant and a
property test. It depends only on `base` and `rackunit`. Nothing exists
for compatibility alone (`docs/HISTORY.md`).

## Source map

- `ledger/page.rkt`: slotted pages, free-space accounting, CRC-32 checksums
- `ledger/crc32.rkt`: CRC-32 against standard vectors
- `ledger-doc/scribblings/ledger.scrbl`: the manual; every public function has rationale, invariant and an executed example
- `ledger-test/`: rackunit tests; one file per layer
- `scripts/fmt-check.rkt`: formatting gate used by CI
- `docs/`: roadmap, ADRs, HISTORY

## Required validation

```
raco test -p ledger
raco setup --doc-index --check-pkg-deps --pkgs ledger
racket scripts/fmt-check.rkt
```

CI runs these on Linux and Windows with Racket 9.0 and 9.3 and renders the
manual to a real HTML file.

## Rules every layer follows

- A layer never reads the file format of the layer above it.
- Every on-disk structure carries a checksum, and the test flips a bit
  to prove the checksum catches it.
- A change to a public function updates its contract, manual section and
  tests in the same change.
- Code comments are in English and restate the invariant next to the loop
  or branch that maintains it.

## Handoff standard

Leave the repository understandable without chat history: a completed
change ships code, tests, manual text and a CHANGELOG entry under
`Unreleased`. Never claim durability from a unit test; record the fault
injection that demonstrated it.

## Documentation languages

Public entry points are English by default. Maintain a complete Chinese
README with reciprocal links; preserve commands, API names and
semantics. The manual is the single normative reference.
