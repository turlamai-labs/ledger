#lang racket/base

;; CRC-32 (IEEE 802.3, the zlib flavour) over bytes. Every page and every WAL
;; frame ends with this checksum so a torn write is detected rather than read
;; back as data.

(require racket/contract)

(provide
 (contract-out
  [crc32 (-> bytes? exact-nonnegative-integer?)]
  [le4->integer (-> bytes? exact-nonnegative-integer?)]))

;; Table-driven; the table is computed once at module load.
(define table
  (let ([t (make-vector 256 0)])
    (for ([i (in-range 0 256)])
      (let loop ([c i] [k 0])
        (cond
          [(>= k 8) (vector-set! t i c)]
          [else
           (loop (if (odd? c)
                     (bitwise-xor (arithmetic-shift c -1) #xEDB88320)
                     (arithmetic-shift c -1))
                 (add1 k))])))
    t))

(define (crc32 bs)
  (define c #xFFFFFFFF)
  (for ([b (in-bytes bs)])
    (set! c (bitwise-xor (arithmetic-shift c -8)
                         (vector-ref table (bitwise-and (bitwise-xor c b) #xFF)))))
  (bitwise-and (bitwise-xor c #xFFFFFFFF) #xFFFFFFFF))

;; Little-endian 4-byte integer as stored in page headers.
(define (le4->integer bs)
  (for/fold ([acc 0]) ([k (in-range 0 4)])
    (bitwise-ior acc (arithmetic-shift (bytes-ref bs k) (* 8 k)))))
