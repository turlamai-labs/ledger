# Ledger

**English** · [简体中文](README.zh-CN.md)

A relational database in Racket, written to be read: slotted pages, a
buffer pool, a B+ tree, a write-ahead log and transactions, each a
module with its invariant next to the code that maintains it. The
query interface targets compatibility with Racket's `db` library.

**Status: skeleton.** Pages with CRC-32 checksums are implemented and
tested. The buffer pool, B+ tree, WAL and SQL layer are the next
milestones.

## Install and run

```
raco pkg install --auto --link
racket -e '(require ledger/main)'
```

```
> (define p (make-page 256))
> (page-insert! p #"customer-7")
0
> (page-ref p 0)
#"customer-7"
> (bytes->page (page->bytes p))
#(struct:page ...)
```

## Layers

| Layer | Responsibility | Status |
|---|---|---|
| `ledger/page` | Slotted pages, free-space accounting, checksums | done |
| `ledger/buffer` | Pin and dirty pages, LRU replacement | next |
| `ledger/btree` | Ordered key/value store over pages | planned |
| `ledger/wal` | Append-only log, redo on recovery | planned |
| `ledger/tx` | Serialisable transactions, lock table | planned |
| `ledger/sql` | Parser, planner, `db`-compatible interface | planned |

## Scope and limits

| Area | Current evidence | Boundary |
|---|---|---|
| Pages | Round-trip, deletion, checksum catches a flipped byte | No compaction yet |
| Checksums | CRC-32 against standard vectors | Not yet persisted anywhere |
| Concurrency | None | Single-threaded until the buffer pool exists |

## Direction

Every layer is written twice: once as code and once as the invariant it
maintains. The manual walks one row from insert to durable write to
crash recovery. See the [roadmap](docs/ROADMAP.md) and
[what was left out](docs/HISTORY.md).

## Contribute

See [CONTRIBUTING](CONTRIBUTING.md) and [SECURITY](SECURITY.md).

[MIT](LICENSE).
