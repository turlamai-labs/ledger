# History: what Ledger leaves out, and why

Ledger has no users to migrate and no files to keep readable, so it
carries nothing for compatibility alone. This file lists what was left
out on purpose. Adding any of these needs an ADR that supersedes this
list.

## Left out of the storage layer

- Variable page sizes in one file. Every page in a database is the same
  size; the size is chosen when the file is created.
- Page-level compression. Compression hides the layout a reader is
  trying to learn.
- Heap files without a slot directory. Every record is reachable
  through a slot.

## Left out of the query layer

- A SQL dialect wider than the planner can explain. Grammar that the
  planner lowers to a nested loop is omitted rather than lowered
  silently.
- Stored procedures, triggers and cursors beyond a single scan.

## Left out of the repository

- A network protocol. Ledger speaks `db` in-process; a server is a
  separate project.
- Python, shell scripts or make. Build and checks are Racket.
- Compatibility with a prior file format. There is none.
