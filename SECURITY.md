# Security policy

**English** · [简体中文](SECURITY.zh-CN.md)

Ledger is a storage engine written to teach. It has no network surface and
no access control: anything that can call it can read the file it opens.

## Reporting a vulnerability

Open a private security advisory at
<https://github.com/turlamai-labs/ledger/security/advisories/new>. Include
the operation, the bytes involved and the Racket version.

## Scope

Reports are welcome for: silent acceptance of a page or log frame whose
checksum does not match, data loss after a crash that the roadmap claims
to survive, and unbounded memory use on a small input. Out of scope:
confidentiality of the database file, which is the caller's
responsibility.
