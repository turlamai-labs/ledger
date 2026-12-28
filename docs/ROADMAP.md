# Roadmap

Milestones are ordered; each one ships code, tests, manual text and a
CHANGELOG entry.

| Milestone | Layer | Content |
|---|---|---|
| D0 (done) | page | Slotted pages: insert, delete, ref, free-space accounting, CRC-32 checksums, round-trip through bytes |
| D1 | buffer | Buffer pool over a file: pin, unpin, dirty, LRU replacement, flush order |
| D2 | btree | B+ tree over pages: ordered insert and lookup, leaf linking, node split and merge, sequential scan |
| D3 | wal | Append-only log frames with checksums, LSN on pages, redo on recovery, tail repair after a torn write |
| D4 | tx | Write-ahead logging protocol, lock table, two-phase locking, serialisable isolation, deadlock detection |
| D5 | sql | A small SQL dialect: parser, planner over the B+ tree, `db`-compatible connection and statement interface |
| D6 | crash | Fault injection at every fsync boundary: a test harness that kills the process and asserts recovery |

## Cross-cutting

- Every layer has a one-paragraph invariant in the manual and a property
  test that checks it.
- The manual follows one row from insert to durable write to recovery.
- No layer knows the file format of a layer above it.
