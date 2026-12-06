import System.Environment (getArgs)
import System.IO (IOMode (ReadMode), hGetContents', hSetEncoding, utf8, withFile)

import Text.Regex.TDFA
import qualified Data.IntMap.Strict as IM
import qualified Data.Set as Set
import Data.IntMap.Strict (IntMap)
import Data.Set (Set)
import Data.Maybe (listToMaybe)

-- Ablauf
-- 1. Input in Hashmap von Int Sets umwandeln. Die Keys sind die IDs und jede ID hat jeden Nachbarn hinterlegt (wenn 3 und 4 verbunden sind, ist im Set von 3 die 4 und im Set von der 4 die 3)
-- 2. In der Hashmap jedes Element durchgehen, bis eins mit 2 genau Nachbarn gefunden wurde (muss eine Ecke sein)
-- 3. Reihe ablaufen und jedem Element eine Koordinate geben
-- 4. Dann ID in nächseter Ebene finden und bei 3. weiter machen, bis keine nächste Reihe mehr gefunden wird
-- 5. Mit den 3 vorgegebenen Koordinaten die relativen Koordinaten in absolute umrechnen und die absolute Koordinate von ID 2026 ausgeben

type IntSetMap = IntMap (Set Int)

type Coordinate = (Int, Int)
type Coords = IntMap Coordinate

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

-- Returns the coordinates of the first layer
walkFirstLayer :: Int -> Int -> Int -> IntSetMap -> Coords -> Coords
walkFirstLayer id x y ids coordinates = 
    if x /= 0 && isCorner id ids 
        then IM.insert id (x,y) coordinates
        else walkFirstLayer next (x+1) y ids (IM.insert id (x,y) coordinates)
    where 
    next = nextToVisit id (Set.toAscList (lookupSet id ids)) ids coordinates

    nextToVisit :: Int -> [Int] -> IntSetMap -> Coords -> Int
    nextToVisit _ [] _ _ = -1
    nextToVisit id (neighbor:neighbors) setMap coordinates = 
        if Set.size (lookupSet neighbor setMap) < 4 && IM.notMember neighbor coordinates 
            then neighbor 
            else nextToVisit id neighbors setMap coordinates

    isCorner :: Int -> IntSetMap -> Bool
    isCorner id ids = Set.size (lookupSet id ids) == 2

walkLayer :: Int -> Int -> Int -> Int -> IntSetMap -> Coords -> Coords
walkLayer id walkDir x y ids coordinates = 
    if next == -1
        then if nextLayersNext == -1
                then newCoordinates
                else walkLayer nextLayersNext (negate walkDir) x (y+1) ids newCoordinates
        else walkLayer next walkDir (x+walkDir) y ids newCoordinates
    where 
    next = nextToVisit id (x+walkDir) y (Set.toAscList (lookupSet id ids)) ids coordinates
    nextLayersNext = jumpToNextLayer (Set.toAscList (lookupSet id ids)) coordinates

    newCoordinates = IM.insert id (x,y) coordinates

    nextToVisit :: Int -> Int -> Int -> [Int] -> IntSetMap -> Coords -> Int
    nextToVisit _ _ _ [] _ _ = -1
    nextToVisit id nextX y (neighbor:neighbors) setMap coordinates = 
        if IM.notMember neighbor coordinates && hasNeighborRightCoordinates (nextX, y-1) (Set.toAscList (lookupSet neighbor ids)) coordinates
            then neighbor 
            else nextToVisit id nextX y neighbors setMap coordinates
        where
        hasNeighborRightCoordinates :: Coordinate -> [Int] -> Coords -> Bool
        hasNeighborRightCoordinates _ [] _ = False
        hasNeighborRightCoordinates coord (neighbor:neighbors) coordinates = IM.lookup neighbor coordinates == Just coord || hasNeighborRightCoordinates coord neighbors coordinates

    isEdge :: Int -> IntSetMap -> Bool
    isEdge id ids = Set.size (lookupSet id ids) == 3

jumpToNextLayer :: [Int] -> Coords -> Int
jumpToNextLayer [] _ = -1
jumpToNextLayer (neighbor:neighbors) coords = 
    if IM.notMember neighbor coords
        then neighbor
        else jumpToNextLayer neighbors coords

add, sub :: Coordinate -> Coordinate -> Coordinate
add (a,b) (c,d) = (a+c, b+d)
sub (a,b) (c,d) = (a-c, b-d)

-- Alle möglichen Transformationen für ein offset
transforms :: [Coordinate -> Coordinate]
transforms = [ 
    \(x,y) -> ( x,  y), \(x,y) -> (-y,  x)
  , \(x,y) -> (-x, -y), \(x,y) -> ( y, -x)
  , \(x,y) -> (-x,  y), \(x,y) -> ( x, -y)
  , \(x,y) -> ( y,  x), \(x,y) -> (-y, -x) 
  ]

-- Testet alle Transformationen und gibt eine Funktion zurück, die eine relative Koordinate zu einer absoluten Koordinate macht (abhängig von den 3 Eingabe Koordinaten)
findTransform :: (Coordinate, Coordinate, Coordinate) -> Coords -> Maybe (Coordinate -> Coordinate)
findTransform (t1, t2, t3) coords =
  case IM.lookup 1 coords of
    Nothing -> Nothing
    Just r1 ->
      case IM.lookup 2 coords of
        Nothing -> Nothing
        Just r2 ->
          case IM.lookup 3 coords of
            Nothing -> Nothing
            Just r3 ->
              listToMaybe
                [ \p -> add (t p) off
                | t <- transforms
                , let off = sub t1 (t r1)
                , add (t r2) off == t2
                , add (t r3) off == t3
                ]

-- Nimmt 3 Koordinaten, findet die Transformationsfunktion um relative Koordinaten zu absoluten zu machen, die zu den Eingabekoordinaten passen
-- und wandelt dann die relativen Koordinaten von der ID in absolute um und gibt diese zurück 
relativeToAbsolute :: (Coordinate, Coordinate, Coordinate) -> Int -> Coords -> Maybe Coordinate
relativeToAbsolute targets id coords =
  case findTransform targets coords of
    Nothing -> Nothing
    Just f ->
      case IM.lookup id coords of
        Nothing -> Nothing
        Just r  -> Just (f r)

solve :: [String] -> Maybe Coordinate
solve input = relativeToAbsolute ((47,30), (29,59), (56,35)) 2026 relativeCoordinates
    where
    ids :: IntSetMap
    ids = parseInput input IM.empty

    corner = searchCorner ids
    firstLayerCoords = walkFirstLayer corner 0 0 ids IM.empty
    nextLayersNext = jumpToNextLayer (Set.toAscList (lookupSet corner ids)) firstLayerCoords
    relativeCoordinates = walkLayer nextLayersNext 1 0 1 ids firstLayerCoords
          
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