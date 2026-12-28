#lang racket/base

;; Slotted pages. A page is the unit of I/O and the unit of caching: fixed
;; size, a header, and variable-length records placed from the end of the
;; page towards the header. The slot directory grows down from the header;
;; free space is the gap between the directory and the records.
;;
;; Layout (integers little-endian):
;;    0  u32  page-id
;;    4  u32  page-size
;;    8  u16  slot-count
;;   10  u16  free-start        offset where the free gap begins
;;   12  u32  checksum          CRC-32 of bytes 16 .. page-size
;;   16  slots: u16 offset, u16 length per slot
;;   free-start .. page-size: records, each stored at its offset
;;
;; A record is never moved inside a page. Deleting marks its slot length 0;
;; compaction is a separate operation the buffer pool decides on.

(require racket/contract)

(provide
 (contract-out
  [make-page (-> exact-positive-integer? page?)]
  [page? (-> any/c boolean?)]
  [page-id (-> page? exact-nonnegative-integer?)]
  [page-size (-> page? exact-positive-integer?)]
  [page-free-bytes (-> page? exact-nonnegative-integer?)]
  [page-insert! (-> page? bytes? (or/c exact-nonnegative-integer? #f))]
  [page-delete! (-> page? exact-nonnegative-integer? boolean?)]
  [page-ref (-> page? exact-nonnegative-integer? (or/c bytes? #f))]
  [page-count (-> page? exact-nonnegative-integer?)]
  [page->bytes (-> page? bytes?)]
  [bytes->page (-> bytes? (or/c page? #f))]
  [page-header-size exact-positive-integer?]
  [page-record-overhead exact-positive-integer?]))

(require "crc32.rkt")

(struct page (buf) #:transparent)

(define page-header-size 16)
;; Per-record slot entry: u16 offset + u16 length.
(define page-record-overhead 4)
(define max-record-size 65535)

;; -- little-endian access over the buffer -----------------------------------

(define (bu16 buf off)
  (bitwise-ior (bytes-ref buf off) (arithmetic-shift (bytes-ref buf (add1 off)) 8)))

(define (put-u16! buf off n)
  (bytes-set! buf off (bitwise-and n #xFF))
  (bytes-set! buf (add1 off) (bitwise-and (arithmetic-shift n -8) #xFF)))

(define (bu32 buf off)
  (bitwise-ior (bu16 buf off) (arithmetic-shift (bu16 buf (+ off 2)) 16)))

(define (put-u32! buf off n)
  (put-u16! buf off (bitwise-and n #xFFFF))
  (put-u16! buf (+ off 2) (bitwise-and (arithmetic-shift n -16) #xFFFF)))

(define (slot-count buf) (bu16 buf 8))
(define (free-start buf) (bu16 buf 10))
(define (set-slot-count! buf n) (put-u16! buf 8 n))
(define (set-free-start! buf n) (put-u16! buf 10 n))
(define (slot-pos slot) (+ page-header-size (* page-record-overhead slot)))

;; -- construction -----------------------------------------------------------

(define (make-page size)
  (unless (<= page-header-size size 65536)
    (raise-argument-error 'make-page "size between 16 and 65536" size))
  (define buf (make-bytes size 0))
  (put-u32! buf 4 size)
  (set-free-start! buf size)
  (page buf))

(define (page-id p) (bu32 (page-buf p) 0))
(define (page-size p) (bu32 (page-buf p) 4))
(define (page-count p) (slot-count (page-buf p)))

;; Bytes still available for records, including their slot entries.
(define (page-free-bytes p)
  (define buf (page-buf p))
  (- (free-start buf) (slot-pos (slot-count buf))))

;; -- insert, delete, read ---------------------------------------------------

;; Returns the new slot index, or #f when the record does not fit.
(define (page-insert! p record)
  (define buf (page-buf p))
  (define n (bytes-length record))
  (cond
    [(or (> n max-record-size)
         (< (page-free-bytes p) (+ page-record-overhead n)))
     #f]
    [else
     (define slot (slot-count buf))
     (define offset (- (free-start buf) n))
     (bytes-copy! buf offset record)
     (put-u16! buf (slot-pos slot) offset)
     (put-u16! buf (+ (slot-pos slot) 2) n)
     (set-slot-count! buf (add1 slot))
     (set-free-start! buf offset)
     slot]))

;; Returns #t when the slot existed and was live.
(define (page-delete! p slot)
  (define buf (page-buf p))
  (and (< slot (slot-count buf))
       (let ([len-pos (+ (slot-pos slot) 2)])
         (if (zero? (bu16 buf len-pos))
             #f
             (begin (put-u16! buf len-pos 0) #t)))))

;; Returns the record bytes, or #f for a missing or deleted slot.
(define (page-ref p slot)
  (define buf (page-buf p))
  (and (< slot (slot-count buf))
       (let ([pos (slot-pos slot)])
         (define len (bu16 buf (+ pos 2)))
         (and (positive? len)
              (subbytes buf (bu16 buf pos) (+ (bu16 buf pos) len))))))

;; -- serialisation -------------------------------------------------------------

;; The checksum covers the slots and records only, so a page written with
;; a stale checksum fails `bytes->page` instead of being read back as data.
(define (compute-checksum buf) (crc32 (subbytes buf page-header-size)))

(define (page->bytes p)
  (define buf (bytes-copy (page-buf p)))
  (put-u32! buf 12 (compute-checksum buf))
  buf)

;; Returns #f when the bytes are not a page or the checksum does not match.
(define (bytes->page bs)
  (and (>= (bytes-length bs) page-header-size)
       (= (bu32 bs 4) (bytes-length bs))
       (let ([buf (bytes-copy bs)])
         (define stored (bu32 buf 12))
         (put-u32! buf 12 0)
         (and (= stored (compute-checksum buf))
              (page buf)))))
