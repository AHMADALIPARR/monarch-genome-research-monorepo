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
(use-modules (srfi srfi-1))
;; Requires monarch_symmetry.scm. Points are disjoint signed (x y tag) sites.
;; The key covers geometry only. It does not replace a symbol ID or assign semantics.
(define (canonical-lex<? a b)
  (cond ((null? a) (not (null? b)))
        ((null? b) #f)
        ((< (car a) (car b)) #t)
        ((> (car a) (car b)) #f)
        (else (canonical-lex<? (cdr a) (cdr b)))))

(define (canonical-ordered<? a b)
  (cond ((null? a) (not (null? b)))
        ((null? b) #f)
        ((equal? (car a) (car b)) (canonical-ordered<? (cdr a) (cdr b)))
        (else (canonical-lex<? (car a) (car b)))))

(define (symbol-canonicalize size topology policy points)
  (define (exact-integer? x) (and (integer? x) (exact? x)))
  (unless (and (list? size) (= (length size) 2)
               (every (lambda (n) (and (exact-integer? n) (> n 0))) size)
               (memq topology '(bounded toroidal))
               (memq policy '(absolute translation dihedral)))
    (error "invalid geometric key parameters" size topology policy))
  (let ((w (car size)) (h (cadr size)))
    (define (shift p x y)
      (let ((a (+ x (car p))) (b (+ y (cadr p))))
        (if (eq? topology 'toroidal)
            (list (modulo a w) (modulo b h) (caddr p))
            (list a b (caddr p)))))
    (define (translate ps a b)
      (sort (map (lambda (p) (shift p a b)) ps) canonical-lex<?))
    (define (orientations)
      (if (eq? policy 'dihedral)
          '(identity reflect-x reflect-y reflect-diagonal reflect-antidiagonal
                     rotate-90 rotate-180 rotate-270)
          '(identity)))
    (define (visit ps consider)
      (cond ((null? ps) (consider '()))
            ((eq? policy 'absolute) (consider (translate ps 0 0)))
            ((eq? topology 'bounded)
             (consider (translate ps (- (apply min (map car ps)))
                                     (- (apply min (map cadr ps))))))
            (else
             ;; Consider translations sending an occupied site to the origin.
             ;; Translating the input permutes this set of anchored candidates.
             (for-each (lambda (p) (consider (translate ps (- (car p)) (- (cadr p))))) ps))))
    (when (and (eq? policy 'dihedral) (not (= w h)))
      (error "dihedral policy requires a square board" size))
    (unless (and (list? points)
                 (every (lambda (p)
                          (and (list? p) (= (length p) 3) (every exact-integer? p)
                               (<= 0 (car p)) (< (car p) w)
                               (<= 0 (cadr p)) (< (cadr p) h)
                               (memv (caddr p) '(-1 1))))
                        points)
                 (= (length points) (length (delete-duplicates (map (lambda (p) (list (car p) (cadr p))) points)))))
      (error "invalid or overlapping signed sites" points))
    (let ((best #f))
      (for-each (lambda (op)
                  (visit (map (lambda (p) (transform-point p '(0 0) op)) points)
                         (lambda (candidate)
                           (when (or (not best) (canonical-ordered<? candidate best))
                             (set! best candidate)))))
                (orientations))
      (list 'rupture-geometry-v1 size topology policy best))))

(define (symbol-equivalence size topology policy a b)
  (equal? (symbol-canonicalize size topology policy a)
          (symbol-canonicalize size topology policy b)))
