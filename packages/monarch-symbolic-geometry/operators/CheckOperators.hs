-- SPDX-License-Identifier: AGPL-3.0-only
module Main (main) where

import Control.Monad (forM_, unless)
import qualified Data.Map.Strict as M
import Data.Ratio ((%))
import qualified Data.Set as S
import System.Exit (die)
import SymbolicOperators

unwrap :: Show a => Either a b -> b
unwrap (Right b) = b
unwrap (Left a) = error (show a)

near :: Double -> Either OperatorError Double -> Bool
near expected (Right actual) = abs (expected - actual) <= 1e-12
near _ _ = False

failure :: OperatorError -> Either OperatorError a -> Bool
failure e (Left actual) = e == actual
failure _ _ = False

main :: IO ()
main = do
  let a = unwrap (symbolId "a")
      b = unwrap (symbolId "b")
      c = unwrap (symbolId "c")
      d = unwrap (symbolId "d")
      z = unwrap (symbolId "z")
      nodeSet = S.fromList [a,b,c,d]
      ab = Transforms a b Translation
      ac = Transforms a c Reflection
      bc = Transforms b c Rotation
      cd' = Transforms c d Scaling
      da = Transforms d a PeriodicProjection
      g = unwrap (graph nodeSet [ab,ac,bc,cd'] [(b,a),(b,c),(d,b)])
      parallel = unwrap (graph nodeSet [ab,Transforms a b Rotation] [])
      cyc = unwrap (graph nodeSet [ab,bc,cd',da] [])
      self = unwrap (graph nodeSet [Transforms a a GraphRewrite] [])
      p = unwrap (compose (singleEdge ab) (singleEdge bc))
      p1 = compose p (singleEdge cd')
      p2 = compose (singleEdge ab) (unwrap (compose (singleEdge bc) (singleEdge cd')))
      point = Geometry "△" [(0,0,0),(1,0,0),(0,1,0)]
      point2 = Geometry "○" [(0,0,0)]
      both = S.fromList [a,b]
      onlyA = S.singleton a
      onlyB = S.singleton b
      sp0 = unwrap (spanOf (-1) 1 both)
      sp1 = unwrap (spanOf 1 2 onlyA)
      sp2 = unwrap (spanOf 2 5 both)
      w = unwrap (window 0 4)
      trace = [Snapshot (-1) onlyA, Snapshot 0 both, Snapshot 1 onlyA,
               Snapshot 2 S.empty, Snapshot 4 onlyB]
      mk geo ctx = Symbol a geo ctx [sp0,sp1] [(2,ab)] both $
                     S.singleton (Provenance "source" "line 1")
      sym = mk (S.fromList [point,point2]) (M.fromList [("a",1),("b",2)])
      symOrder = mk (S.fromList [point2,point]) (M.fromList [("b",2),("a",1)])
      symGlyph = sym {geometries = S.singleton point2}
      cases = [("empty identity rejected", failure EmptyIdentifier (symbolId " \n"))
              ,("canonical identity survives alternate glyph", sameIdentity sym symGlyph)
              ,("different canonical identity not equal", not (sameIdentity sym sym{identity=b}))
              ,("glyph changes change record", canonicalRecord sym /= canonicalRecord symGlyph)
              ,("insertion-order independent record", canonicalRecord sym == canonicalRecord symOrder)
              ,("graph rejects unknown transform endpoint", failure (UnknownVertex z)
                   (graph nodeSet [Transforms a z Scaling] []))
              ,("graph rejects unknown neighbor endpoint", failure (UnknownVertex z)
                   (graph nodeSet [] [(a,z)]))
              ,("graph rejects neighbor self loop", failure (SelfAdjacency a)
                   (graph nodeSet [] [(a,a)]))
              ,("parallel labels retained", transformationEdges parallel ==
                    S.fromList [ab,Transforms a b Rotation])
              ,("directed reachability", reachable g a == Right (S.fromList [b,c,d]))
              ,("sinks have no successors", reachable g d == Right S.empty)
              ,("reachability through cycle terminates", reachable cyc a == Right nodeSet)
              ,("depth unknown vertex rejected", transformationDepth g z == Left (UnknownVertex z))
              ,("longest depth, not number of graph edges", transformationDepth g a == Right 3)
              ,("depth of sink zero", transformationDepth g d == Right 0)
              ,("acyclic graph", not (hasCycle g))
              ,("positive cycle controls", hasCycle cyc && hasCycle self)
              ,("cyclic depth rejected", transformationDepth cyc a == Left CyclicTransformations)
              ,("compose preserves ordered transformations", pathEdges p == [ab,bc])
              ,("path endpoint types preserved", (pathSource p,pathTarget p) == (a,c))
              ,("compose associativity witness", p1 == p2)
              ,("path endpoint mismatch", failure NotComposable (compose (singleEdge bc) (singleEdge ab)))
              ,("all three graph boundaries", graphBoundary g (S.fromList [a,c]) ==
                 Right (Boundary (S.fromList [a,c]) (S.singleton b)
                         (S.fromList [(a,b),(c,b)])))
              ,("whole graph has empty boundary", graphBoundary g nodeSet ==
                 Right (Boundary S.empty S.empty S.empty))
              ,("invalid active span", failure InvalidDuration (spanOf 0 0 both))
              ,("continuous piecewise integration", resonance w a b [sp1,sp0,sp2] == Right (3%4))
              ,("co-activity symmetric", resonance w a b [sp0,sp1,sp2] ==
                   resonance w b a [sp0,sp1,sp2])
              ,("missing intervals are not inactivity", resonance w a b [sp0,sp2] ==
                   Left IncompleteCoverage)
              ,("overlapping intervals rejected", resonance w a b [sp0,sp0,sp1,sp2] ==
                   Left IncompleteCoverage)
              ,("equal intervals co-activity", resonanceDiscrete a b [both,onlyA,onlyB,both] ==
                   Right (1%2))
              ,("empty discrete sample rejected", resonanceDiscrete a b [] == Left InvalidObservationCount)
              ,("discrete resonance range exhaustive (4 bins)", and
                   [either (const False) (\q -> 0 <= q && q <= 1) (resonanceDiscrete a b bins)
                   | bins <- sequence (replicate 4 [S.empty,onlyA,onlyB,both])])
              ,("zero norm makes cosine undefined", cosineDrift [0,0] [1,0] == Left ZeroNorm)
              ,("context dimension mismatch", cosineDrift [0] [1,0] == Left DimensionMismatch)
              ,("non-finite context rejected", cosineDrift [1/0] [1] == Left NonFiniteContext)
              ,("orthogonal drift", near 1 (cosineDrift [1,0] [0,1]))
              ,("antipodal drift", near 2 (cosineDrift [1,0] [-1,0]))
              ,("rescaled finite context avoids overflow", near 0 (cosineDrift [1e300,1e300] [2,2]))
              ,("entry/exit event convention and half-open rate", netRate w trace ==
                    Right (Rates 1 2 (1%4) (1%2) (-1%4)))
              ,("missing rate boundary rejected", netRate w (drop 1 trace) == Left IncompleteCoverage)
              ,("unsorted snapshots rejected", netRate w (reverse trace) == Left InvalidTimestamps)
              ,("bit entropy with zero bins", near 1 (entropy Bits [1,0,1]))
              ,("nat entropy", near (log 2) (entropy Nats [1,1]))
              ,("zero event mass rejected", entropy Bits [0,0] == Left EmptyDistribution)
              ,("normalized alphabet accounts for zero bins", near 0.5 (normalizedEntropy [1,1,0,0]))
              ,("single-bin normalized entropy", near 0 (normalizedEntropy [42]))
              ,("rolling windows", rollingEntropy Bits 2 "aaba" == Right [0,1,1])
              ,("invalid rolling window", rollingEntropy Bits 0 "abab" == Left InvalidWindowSize)
              ,("conditional nonzero mixture", near 0.5
                   (conditionalEntropy Bits [('a','a'),('a','b'),('b','a'),('b','a')]))
              ,("deterministic transition has zero entropy", near 0 (transitionEntropy Bits "abab"))
              ,("variable transition entropy", near (2/3) (transitionEntropy Bits "aaba"))
              ,("missing transition rejected", transitionEntropy Bits "a" == Left EmptyDistribution)
              ,("finite histogram entropy bounds exhaustive", and
                   [either (const False) (\h -> 0 <= h && h <= logBase 2 3 + 1e-12)
                     (entropy Bits [x,y,z']) | x <- [0..5], y <- [0..5], z' <- [0..5],
                                                x+y+z' > 0])
              ]
  forM_ cases $ \(label, ok) -> unless ok (die ("FAIL operators: " ++ label))
  putStrLn ("PASS symbolic operators: " ++ show (length cases) ++ " checks")
