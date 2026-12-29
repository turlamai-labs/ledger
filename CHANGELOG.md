# Changelog

All notable changes to Ledger are recorded here. The format is based on
[Keep a Changelog](https://keepachangelog.com/), and the project adheres to
[Semantic Versioning](https://semver.org/) once a public release is tagged.

## [Unreleased]

### Changed

- CI runs on GitHub's hosted Linux, macOS and Windows runners with Racket
  installed by `setup-racket`; public repositories never use self-hosted
  runners.

### Added

- `ledger/crc32`: CRC-32 (IEEE 802.3) checked against standard vectors.
- `ledger/page`: slotted pages with insert, delete, ref, free-space
  accounting, CRC-32 checksums and round-trip serialisation that rejects a
  flipped byte.
- The Scribble manual, ADR 0001, roadmap and HISTORY.
