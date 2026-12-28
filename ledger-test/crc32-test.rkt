#lang racket/base

;; CRC-32 tests against known vectors.

(require rackunit
         "../ledger/crc32.rkt")

(check-equal? (crc32 #"") #x00000000)
(check-equal? (crc32 #"a") #xE8B7BE43)
(check-equal? (crc32 #"abc") #x352441C2)
(check-equal? (crc32 #"123456789") #xCBF43926)
(check-equal? (crc32 (bytes 0 1 2 3 254 255)) (crc32 (bytes 0 1 2 3 254 255)))

;; The result fits in 32 bits and is never negative.
(check-true (exact-nonnegative-integer? (crc32 #"anything")))
(check-true (<= (crc32 #"anything") #xFFFFFFFF))

(check-equal? (le4->integer (bytes 1 0 0 0)) 1)
(check-equal? (le4->integer (bytes 0 0 0 1)) #x01000000)
