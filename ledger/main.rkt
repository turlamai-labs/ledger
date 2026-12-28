#lang racket/base

;; Ledger: a relational database in Racket that teaches how a database works.
;; Nothing in here opens a file by itself; each layer owns its own state.

(require "crc32.rkt"
         "page.rkt")

(provide (all-from-out "crc32.rkt"
                       "page.rkt"))
