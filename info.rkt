#lang info

(define name "ledger")
(define collection 'multi)
(define version "0.1")
(define pkg-desc "A relational database in Racket that teaches how a database works: slotted pages, B+ trees, write-ahead logging and transactions, with an interface compatible with racket/db")
(define pkg-authors '(turlamai))
(define license 'MIT)

;; Tests ship inside this package (ledger-test/), so rackunit is a runtime
;; dep: `raco setup --check-pkg-deps` classifies ledger-test requires as
;; run-mode (same discipline as lemma and jose).
(define deps '(["base" #:version "9.0"] "rackunit-lib"))
(define build-deps '("racket-doc" "scribble-lib"))
