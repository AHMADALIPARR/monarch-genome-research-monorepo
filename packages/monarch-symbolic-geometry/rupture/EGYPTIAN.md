# Egyptian unit-fraction layer

This is an exact rational encoding, not a positional radix. It operates on normalized scores in [0,1]; signed net rates and physical dimensions remain in their original units.

- Rhind 2/n: 49 historical denominator lists for odd n=5 through 101, transcribed from https://r-knott.surrey.ac.uk/Fractions/egyptian.html. The special historical notation for 2/3 is not treated as a table row; modern greedy encodes it as 1/2 + 1/6.
- Greedy: take d=ceil(1/q) and subtract 1/d until the remainder is zero.
- Rhind-composed: for 3/n, combine the historical 2/n entry with 1/n when denominators remain distinct. Otherwise fall back to greedy.
- Zero is the empty list; one is (1). Denominators must be strictly increasing positive exact integers.
- Limit: 16 terms and maximum denominator 2^256. A bounded partial result is explicitly tagged limit and retains the exact remainder. No silent approximation.
- Different lists can describe the same rational; identity must use the original rational and geometry, not the expansion alone. Neither method is claimed to be shortest in general.

Examples: 2/5 -> (3 15); 3/7 -> (3 11 231) greedy or (4 7 28) Rhind-composed. The first rupture's typed rotation score is 68/68 -> (1).

```scheme
(load "monarch_rupture_data.scm")
(load "monarch_symmetry.scm")
(load "egyptian.scm")
(egyptian-frame-signature (car rupture-frames) 'rhind)
(egyptian-symmetry-score (car rupture-frames) '(24 24) 'rotate-90 #t 'rhind)
```

Independent BigInt rational reference check: 49 historical rows, 7896 stored scores, 15792 round trips across both policies, 72 bounded results, 116 historical/composed policy hits. All exact round trips passed, including any preserved remainder. This was not a Scheme runtime test. The Scheme test driver is included for execution in Guile with exact rational support. No new biological or historical inference is made.

GNU Guile 3.0.10 also passed all 15,850 checks in `check-egyptian.scm`.
Run both Scheme fixtures from the repository root with
`make check-symbolic-rupture-scheme`.
