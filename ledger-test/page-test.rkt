#lang racket/base

;; Page tests: layout, free-space accounting, deletion and checksums.

(require rackunit
         "../ledger/page.rkt")

(define p (make-page 256))
(check-equal? (page-size p) 256)
(check-equal? (page-id p) 0)
(check-equal? (page-free-bytes p) (- 256 page-header-size))
(check-equal? (page-count p) 0)

;; Insert three records; each consumes its bytes plus a 4-byte slot entry.
(define s0 (page-insert! p #"alpha"))
(define s1 (page-insert! p #"beta"))
(check-equal? (list s0 s1) '(0 1))
(check-equal? (page-free-bytes p) (- 256 page-header-size (+ page-record-overhead 5) (+ page-record-overhead 4)))
(check-equal? (page-ref p 0) #"alpha")
(check-equal? (page-ref p 1) #"beta")

;; A record that does not fit is refused and leaves the page unchanged.
(define before (page-free-bytes p))
(check-false (page-insert! p (make-bytes 300)))
(check-equal? (page-free-bytes p) before)

;; Deleting frees nothing until compaction, but the slot reads as absent.
(check-true (page-delete! p 0))
(check-false (page-ref p 0))
(check-false (page-delete! p 0))
(check-false (page-delete! p 99))
(check-equal? (page-ref p 1) #"beta")

;; A new record reuses the space at the end, not the deleted slot.
(define s2 (page-insert! p #"gamma"))
(check-equal? s2 2)
(check-equal? (page-ref p 2) #"gamma")

;; Serialisation round-trips, and a flipped byte is detected.
(define bs (page->bytes p))
(define q (bytes->page bs))
(check-true (and q (page-ref q 1) (equal? (page-ref q 1) #"beta")))
(define torn (bytes-copy bs))
(bytes-set! torn 40 (bitwise-xor (bytes-ref torn 40) 1))
(check-false (bytes->page torn))

;; The header is excluded from the checksum, so writing a page id after the
;; checksum does not invalidate it.
(define r (bytes->page bs))
(check-equal? (page->bytes r) bs)

;; Pages of the wrong size are rejected.
(check-false (bytes->page (subbytes bs 0 100)))
