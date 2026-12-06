import System.Environment (getArgs)
import System.IO (IOMode (ReadMode), hGetContents', hSetEncoding, utf8, withFile)

import Text.Regex.TDFA
import qualified Data.IntMap.Strict as IM
import qualified Data.Set as Set
import Data.IntMap.Strict (IntMap)
import Data.Set (Set)

-- Ablauf
-- 1. Input in Hashmap von Int Sets umwandeln. Die Keys sind die IDs und jede ID hat jeden Nachbarn hinterlegt (wenn 3 und 4 verbunden sind, ist im Set von 3 die 4 und im Set von der 4 die 3)
-- 2. In der Hashmap jedes Element durchgehen, bis eins mit 2 genau Nachbarn gefunden wurde (muss eine Ecke sein)
-- 3. Den Rand ablaufen und jedes Element in ein Set packen
-- 4. Dann ID in nächseter Ebene finden und mit dem Set aus 3. in 5. packen
-- 5. Die Ebene mit gegebener ID ablaufen, dafür wird das Set gebraucht, damit man weiß ob ein Element in der aktuellen Ebene ist (muss ein ELement aus der Ebene als Nachbarn haben). 
--    Jedes Element dieser Ebene wieder in ein Set packen.
-- 6. Dann ID in nächseter Ebene finden und mit Set auf 5. wieder 5. machen. Wenn keine ID für die nächste Ebene gefunden werden kann, ist die letzte angeschaute ID die Mitte

type IntSetMap = IntMap (Set Int)

-- Insert a value into the set at a given key (creates the set if missing)
insertValue :: Int -> Int -> IntSetMap -> IntSetMap
insertValue key val = IM.insertWith Set.union key (Set.singleton val)

-- Lookup the set for a key (returns an empty set if absent)
lookupSet :: Int -> IntSetMap -> Set Int
lookupSet key = IM.findWithDefault Set.empty key

-- All (key, element) pairs in ascending key then ascending element order
toKeyValueLists :: IntSetMap -> [(Int, [Int])]
toKeyValueLists im = [ (k, Set.toAscList s) | (k, s) <- IM.toAscList im]

extractInts :: String -> [Int]
extractInts input =
  let matches = getAllTextMatches (input =~ "[0-9]+") :: [String]
  in map read matches

parseInput :: [String] -> IntSetMap -> IntSetMap
parseInput [] setMap = setMap 
parseInput (x:xs) setMap = parseInput xs (insertInts (head currentInts) (tail currentInts) setMap)
    where 
    currentInts = extractInts x

    insertInts :: Int -> [Int] -> IntSetMap -> IntSetMap
    insertInts _ [] setMap = setMap
    insertInts id (x:xs) setMap = insertInts id xs (insertValue x id (insertValue id x setMap))

-- Returns a corner of the given map
searchCorner :: IntSetMap -> Int
searchCorner setMap = search (toKeyValueLists setMap)
    where
    search :: [(Int, [Int])] -> Int
    search [] = -1
    search (x:xs) = if length (snd x) == 2 then fst x else search xs

-- Returns a set containing all edge elements of the map
walkEdge :: Int -> IntSetMap -> Set.Set Int -> Set.Set Int
walkEdge location ids visited = if next == -1 then visited else walkEdge next ids (Set.insert next visited)
    where 
    next = nextToVisit location (Set.toAscList (lookupSet location ids)) ids visited

    nextToVisit :: Int -> [Int] -> IntSetMap -> Set.Set Int -> Int
    nextToVisit _ [] _ _ = -1
    nextToVisit id (neighbor:neighbors) setMap visited = 
        if Set.size (lookupSet neighbor setMap) < 4 && Set.notMember neighbor visited 
            then neighbor 
            else nextToVisit id neighbors setMap visited

-- Walks the map in circles. If a layer finished, go one layer deeper with the new set
-- Needs a set of all edge elements as lastLayerVisited and a valid first location located one layer deeper then the edge
walkInner :: Int -> IntSetMap -> Set.Set Int -> Set.Set Int -> Int
walkInner location ids lastLayersVisited currentLayerVisited = 
    if next == -1 -- No next for current layer found
        then if nextLayersNext == -1
                then location -- No next element for the next layer found, the current element must be the middle
                else walkInner nextLayersNext ids (Set.insert location currentLayerVisited) (Set.singleton nextLayersNext) -- Go one layer deeper
        else walkInner next ids lastLayersVisited (Set.insert next currentLayerVisited) -- Walk to next element of current layer
    where 
    neighborsList = Set.toAscList (lookupSet location ids)
    next = nextToVisit location neighborsList lastLayersVisited currentLayerVisited
    nextLayersNext = jumpToNextLayer neighborsList lastLayersVisited currentLayerVisited

    -- Returns the id of the next neighbor for the current layer
    -- Returns -1 if not valid next neighbor was found
    nextToVisit :: Int -> [Int] -> Set.Set Int -> Set.Set Int -> Int
    nextToVisit _ [] _ _ = -1
    nextToVisit id (neighbor:neighbors) lLayerVisited cLayerVisited =
        -- Next neighbor must be located beside a element of the last layer and must not be part of the current or last layer 
        if Set.notMember neighbor cLayerVisited && Set.notMember neighbor lLayerVisited && hasVisitedNeighbor (Set.toAscList (lookupSet neighbor ids)) lLayerVisited
            then neighbor 
            else nextToVisit id neighbors lLayerVisited cLayerVisited
        where
        -- Checks if id is located next to a elment of the given set
        hasVisitedNeighbor :: [Int] -> Set.Set Int -> Bool
        hasVisitedNeighbor [] _ = False
        hasVisitedNeighbor (neighbor:neighbors) visited = Set.member neighbor visited || hasVisitedNeighbor neighbors visited 

-- Returns the id of the element of the next layer in the given list of ids
jumpToNextLayer :: [Int] -> Set.Set Int -> Set.Set Int -> Int
jumpToNextLayer [] _ _ = -1
jumpToNextLayer (neighbor:neighbors) visited currentLayerVisited = 
    if Set.notMember neighbor visited && Set.notMember neighbor currentLayerVisited
        then neighbor
        else jumpToNextLayer neighbors visited currentLayerVisited

solve :: [String] -> Int
solve input = walkInner nextAfterCorner ids edgeSet (Set.singleton nextAfterCorner)
    where
    ids :: IntSetMap
    ids = parseInput input IM.empty

    corner = searchCorner ids
    edgeSet = walkEdge corner ids (Set.singleton corner)
    nextAfterCorner = jumpToNextLayer (Set.toAscList (lookupSet (Set.findMin (lookupSet corner ids)) ids)) edgeSet Set.empty
          
-- Each line is turned into a char array
readInputFile :: FilePath -> IO [[Char]]
readInputFile path = withFile path ReadMode $ \handle -> do
  hSetEncoding handle utf8
  lines <$> hGetContents' handle

main :: IO ()
main = do
  args <- getArgs
  case args of
    (file : _) -> do
      ls <- readInputFile file
      print (solve ls)
    [] -> putStrLn "Usage: program <filename>"