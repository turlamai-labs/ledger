#lang scribble/manual
@(require scribble/manual (for-label racket/base
                                      ledger/crc32
                                      ledger/page))

@title{Ledger}
@author{Ji Ren}

Ledger is a relational database written in Racket to be read: every layer
(pages, buffer pool, B+ tree, write-ahead log, transactions) is a module
small enough to hold in your head, with its invariant written next to the
code that maintains it.

@table-of-contents[]

@section{Pages}

@defmodule[ledger/page]

A page is the unit of I/O. Records are placed from the end of the page
towards the header; the slot directory grows down from the header.

@defproc[(make-page [size exact-positive-integer?]) page?]{
Creates an empty page of @racket[size] bytes. Sizes above 65536 are
rejected because offsets are 16-bit.
}

@defproc[(page-insert! [p page?] [record bytes?]) (or/c exact-nonnegative-integer? #f)]{
Stores @racket[record] and returns its slot index, or @racket[#f] when it
does not fit. The page is mutated in place; the buffer pool decides when a
page is written.

@racketblock[
(define p (make-page 256))
(page-insert! p #"customer-7")
]}

@defproc[(page-ref [p page?] [slot exact-nonnegative-integer?]) (or/c bytes? #f)]{
Returns the record in @racket[slot], or @racket[#f] when the slot is
missing or was deleted.
}

@defproc[(page-delete! [p page?] [slot exact-nonnegative-integer?]) boolean?]{
Marks the slot deleted. Space is reclaimed by compaction, which is a
separate operation.
}

@defproc[(page->bytes [p page?]) bytes?]]{Serialises the page and writes
its CRC-32 over the slots and records.}

@defproc[(bytes->page [bs bytes?]) (or/c page? #f)]{
Parses a page, or returns @racket[#f] when the size field does not match
or the checksum does not match.
}

@section{Checksums}

@defmodule[ledger/crc32]

@defproc[(crc32 [bs bytes?]) exact-nonnegative-integer?]{
CRC-32 (IEEE 802.3) of @racket[bs]; the same value zlib reports.
}
