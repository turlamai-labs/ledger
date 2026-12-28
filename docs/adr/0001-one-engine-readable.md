# ADR 0001: One storage engine, written to be read, with a `db` interface

- Status: accepted
- Date: 2026-12-28

## Context

A database teaches through its layers: pages, buffer pool, B+ tree, write
ahead log, transactions. Existing engines hide those layers behind
decades of features. A teaching engine has to show every layer and still
expose an interface a Racket programmer can call without learning a new
API.

## Decision

Ledger is one storage engine in Racket with explicit layers and a
`db`-compatible surface. Each layer is a module with a written invariant
and a property test. The engine speaks in-process; no server.

## Consequences

- A reader can open the buffer pool in the REPL, pin a page and print it.
- Compatibility with `db` is a surface, not a constraint on the layers
  below it. Where the `db` contract and the lesson disagree, the lesson
  wins and the manual says so.
- Durability claims are tested by fault injection (milestone D6), not by
  argument.
- Performance is a secondary goal. Simple algorithms that read clearly
  come first; optimisations need a benchmark and a paragraph in the
  manual.

## Alternatives considered

- Wrapping SQLite. Nothing is learned about the layers, and the lesson
  is the point.
- Implementing a server protocol. It adds a layer that is not the
  subject.
