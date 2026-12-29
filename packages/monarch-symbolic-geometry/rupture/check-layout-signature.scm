; =======================================================================
; SOVEREIGN LEVIATHAN NODE LICENSE
; License-ID: SL-AGPL3-001 | Covenant-Version: 1.0
; SPDX-License-Identifier: LicenseRef-Sovereign-Leviathan-SL-AGPL3-001
; Copyright (C) 2026 SnapKittyWest. Ahmad Ali Parr, Bel Esprit D'Accord Irrevocable Trust.
; ========================================================================
;
; This file is a covered work under the GNU Affero General Public License,
; version 3, together with the Sovereign Leviathan additional terms.
;
; Hark, though this node be but a spark,
; Its covenant endureth through the dark.
;
; Ignorantia juris non excusat.
; ========================================================================
;; Synthetic board: colors are site labels, not signed entry/exit events.
(load "monarch_symmetry.scm")
(load "egyptian.scm")

(define symbol-candidate
  '((dimensions 9 9)
    (radix . 10)
    (total . 81)
    (red . 77)
    (green . 4)
    (density . 4/81)
    (unit-fractions 21 567)
    (coordinates (0 0) (8 0) (0 8) (8 8))
    (topology . toroidal)
    (semantics . unassigned)))

(define center '((3 3) (4 3) (3 4) (4 4)))
(define corners (field 'coordinates symbol-candidate))
(define board (field 'dimensions symbol-candidate))

(define (dimensions points)
  (define (span project)
    (let ((axis (map project points)))
      (+ 1 (- (apply max axis) (apply min axis)))))
  (list (span car) (span cadr)))

(define (occupied-neighbors p sites size topology)
  (let ((width (car size)) (height (cadr size)))
    (define (neighbor d)
      (let ((x (+ (car p) (car d))) (y (+ (cadr p) (cadr d))))
        (case topology
          ((bounded) (list x y))
          ((toroidal) (list (modulo x width) (modulo y height)))
          (else (error "unknown boundary rule" topology)))))
    ;; The fixture uses a fixed 9×9 board and distinct in-domain points.
    (select (lambda (q) (member q sites))
            (map neighbor '((-1 0) (1 0) (0 -1) (0 1))))))

(define (components sites neighbors)
  (define (visit queue seen)
    (cond ((null? queue) seen)
          ((member (car queue) seen) (visit (cdr queue) seen))
          (else (visit (append (neighbors (car queue)) (cdr queue))
                       (cons (car queue) seen)))))
  (let loop ((remaining sites) (n 0))
    (if (null? remaining) n
        (let ((seen (visit (list (car remaining)) '())))
          (loop (select (lambda (p) (not (member p seen))) remaining)
                (+ 1 n))))))

(define (graph-signature sites topology)
  (define (neighbors p) (occupied-neighbors p sites board topology))
  (list (components sites neighbors)
        (/ (apply + (map (lambda (p) (length (neighbors p))) sites)) 2)))

(define (tally sites)
  (let ((total (apply * board)) (green (length sites)))
    (list total (- total green) green (/ green total))))

(define checked 0)
(define (check label actual expected)
  (if (not (equal? actual expected))
      (error "layout signature check failed" label actual expected)
      (set! checked (+ checked 1))))

(check 'corner-tally (tally corners) '(81 77 4 4/81))
(check 'center-tally (tally center) (tally corners))
(check 'metadata-tally
       (map (lambda (key) (field key symbol-candidate)) '(total red green density))
       (tally corners))
(check 'density-decodes (egyptian-decode (field 'unit-fractions symbol-candidate))
       (field 'density symbol-candidate))
(check 'exact-greedy (egyptian-encode (field 'density symbol-candidate) 'greedy)
       '(ok greedy (21 567) 0))
(check 'corner-bounds (dimensions corners) '(9 9))
(check 'center-bounds (dimensions center) '(2 2))
(check 'bounded-corners (graph-signature corners 'bounded) '(4 0))
(check 'bounded-center (graph-signature center 'bounded) '(1 4))
(check 'toroidal-corners
       (graph-signature corners (field 'topology symbol-candidate)) '(1 4))
(check 'toroidal-center (graph-signature center 'toroidal) '(1 4))
(check 'wrapped-edge (member '(8 0) (occupied-neighbors '(0 0) corners board 'toroidal))
       '((8 0) (0 8)))
(check 'no-semantics (field 'semantics symbol-candidate) 'unassigned)
(check 'scheme-roundtrip
       (call-with-input-string
         (call-with-output-string (lambda (port) (write symbol-candidate port))) read)
       symbol-candidate)
(display "Quantity/geometry/topology checks: ") (display checked) (newline)
