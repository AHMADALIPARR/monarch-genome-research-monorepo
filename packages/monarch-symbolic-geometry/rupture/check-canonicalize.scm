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
(load "check-layout-signature.scm")
(load "canonicalize.scm")

(define board9 '(9 9))
(define a (tag-points corners 1))
(define b (tag-points center 1))
(define (equiv topology policy p q)
  (symbol-equivalence board9 topology policy p q))
(define (key topology policy p)
  (symbol-canonicalize board9 topology policy p))
(define (shift-by sites dx dy)
  (map (lambda (p)
         (list (modulo (+ dx (car p)) 9) (modulo (+ dy (cadr p)) 9) (caddr p)))
       sites))
(define (denied? f)
  (catch #t (lambda () (f) #f) (lambda args #t)))

(check 'same-counts-not-absolute (equiv 'toroidal 'absolute a b) #f)
(check 'bounded-translation-distinct (equiv 'bounded 'translation a b) #f)
(check 'bounded-dihedral-distinct (equiv 'bounded 'dihedral a b) #f)
(check 'toroidal-translation-witness (shift-by a 4 4) '((4 4 1) (3 4 1) (4 3 1) (3 3 1)))
(check 'toroidal-translation-equal (equiv 'toroidal 'translation a b) #t)
(check 'toroidal-dihedral-equal (equiv 'toroidal 'dihedral a b) #t)
(check 'reordered (equiv 'toroidal 'absolute a (reverse a)) #t)
(check 'topology-tag
       (equal? (key 'bounded 'translation b) (key 'toroidal 'translation b)) #f)
(check 'policy-tag
       (equal? (key 'toroidal 'translation b) (key 'toroidal 'dihedral b)) #f)
(check 'opposite-event-polarity (equiv 'toroidal 'dihedral a (tag-points corners -1)) #f)
(check 'empty-mask (equiv 'toroidal 'dihedral '() '()) #t)
(check 'rectangular-quarter-turns
       (denied? (lambda () (symbol-canonicalize '(8 9) 'toroidal 'dihedral a))) #t)
(check 'duplicate-sites
       (denied? (lambda () (key 'toroidal 'absolute '((0 0 1) (0 0 -1))))) #t)
(check 'out-of-range (denied? (lambda () (key 'toroidal 'translation '((-1 0 1))))) #t)

(define asymmetric '((0 0 1) (1 0 -1) (1 2 1)))
(define rotated '((5 3 1) (5 4 -1) (3 4 1)))
(define mirrored '((5 3 1) (4 3 -1) (4 5 1)))
(check 'quarter-turn-not-translation (equiv 'bounded 'translation asymmetric rotated) #f)
(check 'quarter-turn-dihedral (equiv 'bounded 'dihedral asymmetric rotated) #t)
(check 'reflection-not-translation (equiv 'bounded 'translation asymmetric mirrored) #f)
(check 'reflection-dihedral (equiv 'bounded 'dihedral asymmetric mirrored) #t)
(check 'toroidal-rotation (equiv 'toroidal 'dihedral asymmetric rotated) #t)
(check 'toroidal-reflection (equiv 'toroidal 'dihedral asymmetric mirrored) #t)
(do ((x 0 (+ x 1))) ((= x 9))
  (do ((y 0 (+ y 1))) ((= y 9))
    (check (list 'toroidal-shift x y)
           (equiv 'toroidal 'translation asymmetric (shift-by asymmetric x y)) #t)))
(check 'graph-summary-not-complete
       (graph-signature '((0 0) (2 0)) 'toroidal)
       (graph-signature '((0 0) (3 0)) 'toroidal))
(check 'different-separation
       (equiv 'toroidal 'dihedral '((0 0 1) (2 0 1)) '((0 0 1) (3 0 1))) #f)
(display "Total layout/canonicalization checks: ") (display checked) (newline)
