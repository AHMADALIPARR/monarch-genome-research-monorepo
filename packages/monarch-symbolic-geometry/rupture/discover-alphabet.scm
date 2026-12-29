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
(use-modules (srfi srfi-1) (ice-9 match))
(load "monarch_rupture_data.scm")
(load "monarch_symmetry.scm")
(load "egyptian.scm")
(load "canonicalize.scm")

(define (increment! table key n)
  (hash-set! table key (+ n (hash-ref table key 0))))
(define (hash-size table)
  (hash-count (lambda (k v) #t) table))

;; Source observations are half-open, contiguous frame ranges. Extract the
;; signed sites once and give each exact mask a deterministic local ID.
(define (extract-source frames)
  (let ((masks (make-hash-table)))
    (let loop ((todo frames) (next 0) (records '()))
      (if (null? todo)
          (begin
            (unless (= next rupture-source-frame-count)
              (error "source frame count mismatch" next))
            (list (hash-size masks) (reverse records)))
          (let* ((frame (car todo))
                 (start (field 'source-start frame))
                 (end (field 'source-end-exclusive frame))
                 (sites (rupture-points frame #t))
                 (key (symbol-canonicalize rupture-lattice-size 'bounded 'absolute sites))
                 (entry (count (lambda (p) (= (caddr p) 1)) sites))
                 (exit (- (length sites) entry))
                 (id (or (hash-ref masks key)
                         (let ((id (+ 1 (hash-size masks))))
                           (hash-set! masks key id)
                           id))))
            (unless (and (= start next) (> end start)
                         (= entry (field 'entry-count frame))
                         (= exit (field 'exit-count frame))
                         (= (- entry exit) (field 'net-change frame)))
              (error "source observation mismatch" start))
            (loop (cdr todo) end (cons (list id start end sites entry exit) records)))))))

(define (discover records topology policy)
  (let ((classes (make-hash-table)) (by-mask (make-hash-table))
        (counts (make-hash-table)) (edges (make-hash-table)))
    (let loop ((todo records) (prior #f) (saved '()))
      (if (null? todo)
          (list topology policy (reverse saved) counts edges by-mask)
          (match (car todo)
            ((raw-id start end sites entry exit)
             (let* ((existing (hash-ref by-mask raw-id))
                    (key (and (not existing)
                              (symbol-canonicalize rupture-lattice-size topology policy sites)))
                    (known (or existing (hash-ref classes key)))
                    (id (or known (+ 1 (hash-size classes))))
                    (frames (- end start))
                    (density (/ (+ entry exit) (apply * rupture-lattice-size))))
               (unless existing (hash-set! by-mask raw-id id))
               (unless known (hash-set! classes key id))
               ;; Within-run frames contribute self transitions. Between-run
               ;; edges can also be self transitions after canonicalization.
               (increment! counts id frames)
               (when (> frames 1) (increment! edges (list id id) (- frames 1)))
               (when prior (increment! edges (list prior id) 1))
               (loop (cdr todo) id
                     (if known saved
                         (cons (list id start entry exit density
                                     (egyptian-encode density 'greedy)
                                     'unassigned key)
                               saved))))))))))

(define (emit-report result records dump?)
  (match result
    ((topology policy classes counts edges by-mask)
     (let* ((frames (hash-fold (lambda (id n s) (+ n s)) 0 counts))
            (pairs (hash-fold (lambda (edge n s) (+ n s)) 0 edges))
            (self (hash-fold (lambda (edge n s)
                               (+ s (if (= (car edge) (cadr edge)) n 0))) 0 edges))
            (leaders (sort (map (lambda (r)
                                  (list (car r) (hash-ref counts (car r)) (cadr r)))
                                classes)
                           (lambda (a b)
                             (or (> (cadr a) (cadr b))
                                 (and (= (cadr a) (cadr b)) (< (car a) (car b))))))))
       (unless (and (= frames rupture-source-frame-count) (= pairs (- frames 1))
                    (= (length records) 282))
         (error "recurrence or transition accounting mismatch"))
       (write (list topology policy 'classes (length classes)
                    'frames frames 'transition-steps pairs 'self-steps self
                    'distinct-edges (hash-size edges)
                    'leaders-id-frames-first-source-frame (take leaders (min 3 (length leaders)))))
       (newline)
       (force-output)
       (when dump?
         (for-each (lambda (record)
                     (let ((raw-id (car record)))
                       (write (list 'observation (cadr record) (caddr record) raw-id
                                    (hash-ref by-mask raw-id)))
                       (newline)))
                   records)
         (for-each (lambda (r)
                     (write (list 'class (car r) 'frame-count (hash-ref counts (car r)) (cdr r)))
                     (newline))
                   classes)
         (for-each (lambda (edge) (write (list 'edge edge (hash-ref edges edge))) (newline))
                   (sort (hash-map->list (lambda (edge n) edge) edges) canonical-lex<?)))))))

;; Direct orbit check for equal signed tallies: anchor one source point, try
;; every same-polarity target anchor, then compare a membership grid. This
;; never constructs or compares canonical keys.
(define (same-toroidal-orbit? a b)
  (let* ((n (car rupture-lattice-size))
         (grid (make-vector (* n n) 0)))
    (define (index x y) (+ (modulo x n) (* n (modulo y n))))
    (for-each (lambda (p) (vector-set! grid (index (car p) (cadr p)) (caddr p))) b)
    (if (null? a) (null? b)
        (any (lambda (swap?)
               (any (lambda (sx)
                      (any (lambda (sy)
                             (define (x p) (* sx ((if swap? cadr car) p)))
                             (define (y p) (* sy ((if swap? car cadr) p)))
                             (let ((u (car a)))
                               (any (lambda (v)
                                      (and (= (caddr u) (caddr v))
                                           (let ((dx (- (car v) (x u)))
                                                 (dy (- (cadr v) (y u))))
                                             (every (lambda (p)
                                                      (= (caddr p)
                                                         (vector-ref grid (index (+ dx (x p))
                                                                                 (+ dy (y p))))))
                                                    a))))
                                    b)))
                           '(-1 1)))
                    '(-1 1)))
             '(#f #t)))))

(define (check-pairs records result)
  (let ((by-mask (list-ref result 5)) (checked 0)
        (seen (make-hash-table)))
    (define distinct
      (filter (lambda (r)
                (let ((id (car r)))
                  (and (not (hash-ref seen id))
                       (begin (hash-set! seen id #t) #t))))
              records))
    (let loop ((todo distinct))
      (unless (null? todo)
        (let ((a (car todo)))
          (for-each (lambda (b)
                      (when (equal? (drop a 4) (drop b 4))
                        (set! checked (+ 1 checked))
                        (unless (eq? (same-toroidal-orbit? (list-ref a 3) (list-ref b 3))
                                     (= (hash-ref by-mask (car a)) (hash-ref by-mask (car b))))
                          (error "direct orbit disagrees with canonicalization" (car a) (car b)))))
                    (cdr todo))
          (loop (cdr todo)))))
    (write (list 'direct-orbit-equal-tally-pairs-checked checked))
    (newline)))

(define (main args)
  (unless (or (null? args) (equal? args '("--registry")))
    (error "usage: discover-alphabet.scm [--registry]"))
  (match (extract-source rupture-frames)
    ((raw-count records)
     (unless (= raw-count 33) (error "distinct source-mask count mismatch" raw-count))
     (write (list 'source 'signed-masks raw-count 'runs (length records)
                  'frames rupture-source-frame-count))
     (newline)
     (force-output)
     (for-each (lambda (setting)
                 (let ((result (discover records (car setting) (cadr setting))))
                   (emit-report result records (not (null? args)))
                   (when (equal? setting '(toroidal dihedral))
                     (check-pairs records result))))
               '((bounded absolute) (bounded translation) (bounded dihedral)
                 (toroidal translation) (toroidal dihedral))))))

(main (cdr (command-line)))
