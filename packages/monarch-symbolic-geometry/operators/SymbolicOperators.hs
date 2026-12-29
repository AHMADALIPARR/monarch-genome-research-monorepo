-- SPDX-License-Identifier: AGPL-3.0-only
module SymbolicOperators
  ( SymbolId, symbolId, identifier, Geometry(..), Provenance(..), Symbol(..)
  , TransformKind(..), TransformEdge(..), TransformPath, pathSource, pathTarget, pathEdges
  , SymbolGraph, graph, transformationEdges, reachable, hasCycle, transformationDepth
  , singleEdge, compose, Boundary(..), graphBoundary
  , canonicalRecord, sameIdentity
  , Seconds, Window, window, Span, spanOf, Snapshot(..), Rates(..)
  , resonance, resonanceDiscrete, cosineDrift, netRate
  , EntropyBase(..), entropy, normalizedEntropy, rollingEntropy
  , conditionalEntropy, transitionEntropy, OperatorError(..)
  ) where

import Control.Monad (foldM)
import Data.List (sortOn, tails)
import qualified Data.Map.Strict as M
import Data.Ratio ((%))
import qualified Data.Set as S
import Numeric.Natural (Natural)

newtype SymbolId = SymbolId {identifier :: String} deriving (Eq, Ord, Show)

symbolId :: String -> Either OperatorError SymbolId
symbolId s
  | null s || all (flip elem " \t\r\n") s = Left EmptyIdentifier
  | otherwise = Right (SymbolId s)

data Geometry = Geometry
  { glyph :: String
  , vertices :: [(Rational, Rational, Rational)]
  } deriving (Eq, Ord, Show)

data Provenance = Provenance
  { source :: String
  , locator :: String
  } deriving (Eq, Ord, Show)

data TransformKind = Translation | Rotation | Reflection | Scaling
                   | GeometricInversion | GraphRewrite | PeriodicProjection
  deriving (Eq, Ord, Show)

data TransformEdge = Transforms
  { origin :: SymbolId
  , target :: SymbolId
  , transformation :: TransformKind
  } deriving (Eq, Ord, Show)

data Symbol = Symbol
  { identity :: SymbolId
  , geometries :: S.Set Geometry
  , context :: M.Map String Rational
  , activity :: [Span]
  , history :: [(Seconds, TransformEdge)]
  , neighbors :: S.Set SymbolId
  , provenance :: S.Set Provenance
  } deriving (Eq, Show)

sameIdentity :: Symbol -> Symbol -> Bool
sameIdentity a b = identity a == identity b

-- Explicit field order, ordered sets/maps and Haskell string escaping.
-- Trace order is significant for simultaneous edges; stable sorting preserves it.
canonicalRecord :: Symbol -> String
canonicalRecord s = "MONARCH-SYMBOL-1 " ++ show
  ( identifier (identity s), S.toAscList (geometries s), M.toAscList (context s)
  , sortOn spanStart (activity s), sortOn fst (history s)
  , S.toAscList (neighbors s), S.toAscList (provenance s) )

data OperatorError = EmptyIdentifier | UnknownVertex SymbolId | SelfAdjacency SymbolId
  | NotComposable | CyclicTransformations | InvalidDuration | IncompleteCoverage
  | InvalidTimestamps | InvalidObservationCount | ZeroNorm | DimensionMismatch
  | NonFiniteContext | EmptyDistribution | InvalidWindowSize
  deriving (Eq, Show)

data SymbolGraph = Graph (S.Set SymbolId)
  (M.Map SymbolId (S.Set SymbolId)) (M.Map SymbolId (S.Set SymbolId))
  (S.Set TransformEdge)

graph :: S.Set SymbolId -> [TransformEdge] -> [(SymbolId, SymbolId)]
      -> Either OperatorError SymbolGraph
graph nodes edges adjacent = do
  mapM_ (known nodes) $ concatMap (\e -> [origin e,target e]) edges
  mapM_ (uncurry validateAdjacency) adjacent
  pure $ Graph nodes (index [(origin e,target e) | e <- edges])
    (index $ adjacent ++ map (\(a,b) -> (b,a)) adjacent)
    (S.fromList edges)
  where
    index pairs = M.fromListWith S.union [(a,S.singleton b) | (a,b) <- pairs]
    validateAdjacency a b = do
      known nodes a
      known nodes b
      if a == b then Left (SelfAdjacency a) else Right ()

transformationEdges :: SymbolGraph -> S.Set TransformEdge
transformationEdges (Graph _ _ _ labels) = labels

known :: S.Set SymbolId -> SymbolId -> Either OperatorError ()
known nodes n = if S.member n nodes then Right () else Left (UnknownVertex n)

next :: M.Map SymbolId (S.Set SymbolId) -> SymbolId -> S.Set SymbolId
next m n = M.findWithDefault S.empty n m

reachable :: SymbolGraph -> SymbolId -> Either OperatorError (S.Set SymbolId)
reachable (Graph nodes arcs _ _) start = do
  known nodes start
  pure (traverseGraph S.empty (next arcs start))
  where
    traverseGraph visited pending = case S.minView pending of
      Nothing -> visited
      Just (n,rest)
        | S.member n visited -> traverseGraph visited rest
        | otherwise -> traverseGraph (S.insert n visited) (S.union rest (next arcs n))

-- Memoized longest directed path; gray vertices detect back edges.
allDepths :: S.Set SymbolId -> M.Map SymbolId (S.Set SymbolId) ->
             Either OperatorError (M.Map SymbolId Int)
allDepths entries arcs = foldM (visit S.empty) M.empty (S.toAscList entries)
  where
    visit gray memo n
      | S.member n gray = Left CyclicTransformations
      | M.member n memo = Right memo
      | otherwise = do
          let successors = S.toAscList (next arcs n)
          done <- foldM (visit (S.insert n gray)) memo successors
          values <- mapM (\v -> maybe (Left (UnknownVertex v)) Right (M.lookup v done))
                         successors
          pure (M.insert n (maximum (0 : map (+1) values)) done)

hasCycle :: SymbolGraph -> Bool
hasCycle (Graph nodes arcs _ _) = case allDepths nodes arcs of
  Left CyclicTransformations -> True
  _ -> False

transformationDepth :: SymbolGraph -> SymbolId -> Either OperatorError Int
transformationDepth (Graph nodes arcs _ _) n = do
  known nodes n
  d <- allDepths (S.singleton n) arcs
  maybe (Left (UnknownVertex n)) Right (M.lookup n d)

data TransformPath = Path
  { pathSource :: SymbolId
  , pathTarget :: SymbolId
  , pathEdges :: [TransformEdge]
  } deriving (Eq, Show)

singleEdge :: TransformEdge -> TransformPath
singleEdge e = Path (origin e) (target e) [e]

compose :: TransformPath -> TransformPath -> Either OperatorError TransformPath
compose p q
  | pathTarget p == pathSource q = Right $ Path (pathSource p) (pathTarget q)
                                               (pathEdges p ++ pathEdges q)
  | otherwise = Left NotComposable

data Boundary = Boundary
  { internal :: S.Set SymbolId
  , external :: S.Set SymbolId
  , crossing :: S.Set (SymbolId,SymbolId)
  } deriving (Eq, Show)

-- Edges are oriented from the cluster to its complement only in this return value.
graphBoundary :: SymbolGraph -> S.Set SymbolId -> Either OperatorError Boundary
graphBoundary (Graph nodes _ links _) cluster = do
  mapM_ (known nodes) cluster
  let edges = S.fromList [(a,b) | a <- S.toAscList cluster
                               , b <- S.toAscList (S.difference (next links a) cluster)]
  pure (Boundary (S.map fst edges) (S.map snd edges) edges)

type Seconds = Rational

data Window = Window Seconds Seconds deriving (Eq, Ord, Show)
window :: Seconds -> Seconds -> Either OperatorError Window
window a b = if a < b then Right (Window a b) else Left InvalidDuration

data Span = Span Seconds Seconds (S.Set SymbolId) deriving (Eq, Ord, Show)
spanOf :: Seconds -> Seconds -> S.Set SymbolId -> Either OperatorError Span
spanOf a b on = do
  _ <- window a b
  pure (Span a b on)

spanStart :: Span -> Seconds
spanStart (Span a _ _) = a

-- Piecewise constant activity on half-open intervals. Exact rational integration.
-- Alignment must cover the whole window exactly once; unknown is not inactive.
resonance :: Window -> SymbolId -> SymbolId -> [Span] -> Either OperatorError Rational
resonance (Window lo hi) i j xs = do
  (end, coactive) <- foldM step (lo,0) clipped
  if end == hi then Right (coactive / (hi-lo)) else Left IncompleteCoverage
  where
    clipped = sortOn spanStart
      [Span (max a lo) (min b hi) on | Span a b on <- xs, max a lo < min b hi]
    step (end,total) (Span a b on)
      | end /= a = Left IncompleteCoverage
      | S.member i on && S.member j on = Right (b,total + b-a)
      | otherwise = Right (b,total)

resonanceDiscrete :: SymbolId -> SymbolId -> [S.Set SymbolId]
                  -> Either OperatorError Rational
resonanceDiscrete _ _ [] = Left InvalidObservationCount
resonanceDiscrete i j xs =
  Right (toInteger (length (filter (\on -> S.member i on && S.member j on) xs))
        % toInteger (length xs))

cosineDrift :: [Double] -> [Double] -> Either OperatorError Double
cosineDrift a b
  | length a /= length b = Left DimensionMismatch
  | any (\x -> isNaN x || isInfinite x) (a ++ b) = Left NonFiniteContext
  | sa == 0 || sb == 0 = Left ZeroNorm
  | otherwise = Right (1 - max (-1) (min 1 (sum (zipWith (*) u v) / (norm u * norm v))))
  where
    sa = maximum (0 : map abs a)
    sb = maximum (0 : map abs b)
    u = map (/sa) a
    v = map (/sb) b
    norm x = sqrt (sum (map (\z -> z*z) x))

data Snapshot = Snapshot Seconds (S.Set SymbolId) deriving (Eq, Show)

data Rates = Rates
  { entries :: Integer
  , exits :: Integer
  , entryRate :: Rational
  , exitRate :: Rational
  , net :: Rational
  } deriving (Eq, Show)

-- Changes occur at the newer snapshot's timestamp. The first snapshot defines
-- initial state only. Events in [lo,hi) are normalized by seconds, not symbols.
netRate :: Window -> [Snapshot] -> Either OperatorError Rates
netRate (Window lo hi) xs = case xs of
  [] -> Left InvalidObservationCount
  [Snapshot _ _] -> Left InvalidObservationCount
  Snapshot first _ : _
    | any (\(Snapshot a _,Snapshot b _) -> a >= b) pairs -> Left InvalidTimestamps
    | first >= lo || ending < hi -> Left IncompleteCoverage
    | otherwise -> Right (Rates e x (fromInteger e/d) (fromInteger x/d) (fromInteger (e-x)/d))
  where
    pairs = zip xs (drop 1 xs)
    Snapshot ending _ = last xs
    d = hi-lo
    bins = [(S.difference new old,S.difference old new) |
              (Snapshot _ old, Snapshot t new) <- pairs, lo <= t, t < hi]
    e = sum [toInteger (S.size a) | (a,_) <- bins]
    x = sum [toInteger (S.size b) | (_,b) <- bins]

data EntropyBase = Bits | Nats deriving (Eq, Show)

entropy :: EntropyBase -> [Natural] -> Either OperatorError Double
entropy base counts
  | total == 0 = Left EmptyDistribution
  | otherwise = Right (sum $ map contribution counts)
  where
    total = toInteger (sum counts)
    logarithm = case base of Bits -> logBase 2; Nats -> log
    contribution n
      | p == 0 = 0   -- zero mass, including values below representable Double
      | otherwise = -(p * logarithm p)
      where p = fromRational (toInteger n % total)

-- Normalize by the declared finite alphabet size, including zero-count bins.
normalizedEntropy :: [Natural] -> Either OperatorError Double
normalizedEntropy counts = do
  h <- entropy Bits counts
  pure (if length counts == 1 then 0 else h / logBase 2 (fromIntegral (length counts)))

rollingEntropy :: Ord a => EntropyBase -> Int -> [a] -> Either OperatorError [Double]
rollingEntropy base width xs
  | width <= 0 || width > length xs = Left InvalidWindowSize
  | otherwise = mapM (entropy base . histogram) windows
  where
    windows = take (length xs - width + 1) $ map (take width) (tails xs)

histogram :: Ord a => [a] -> [Natural]
histogram xs = M.elems (M.fromListWith (+) [(x,1) | x <- xs])

conditionalEntropy :: (Ord a, Ord b) => EntropyBase -> [(a,b)] -> Either OperatorError Double
conditionalEntropy _ [] = Left EmptyDistribution
conditionalEntropy base xs = sum <$> mapM conditional (M.elems grouped)
  where
    grouped = M.fromListWith (++) [(a,[b]) | (a,b) <- xs]
    conditional ys = (* fromRational (toInteger (length ys) % toInteger (length xs)))
                     <$> entropy base (histogram ys)

transitionEntropy :: Ord a => EntropyBase -> [a] -> Either OperatorError Double
transitionEntropy base xs = conditionalEntropy base (zip xs (drop 1 xs))
