-- Ablauf
-- 1. Datei als 2D Char Liste "Map" einlesen
-- 2. Map in [(y,x)] Liste von Bäumen umwandeln
-- 3. Liste von Bäumen in Set umwandeln, um mit O(log n) zu überprüfen ob ein Baum existiert an einer bestimmten Coordinate
-- 4. Größte X oder Y Koordiante ermittelns
-- 4. Für jeden Baum aus der Bäume Liste für jede Size überprüfen ob ein Quadrat existiert bis Size eine größere Koordinate als die Größte erzeugt
--    Immer wenn ein Quadrat existiert + 1 rechnen

import Data.List (foldl')
import qualified Data.Set as Set
import System.Environment (getArgs)
import System.IO (IOMode (ReadMode), hGetContents, hSetEncoding, openFile, utf8)

import Debug.Trace (trace)

readMap :: FilePath -> IO [[Char]]
readMap path = do
  handle <- openFile path ReadMode
  hSetEncoding handle utf8
  content <- hGetContents handle
  let rows = lines content
      charCount = foldl' (\acc c -> c `seq` acc + 1) 0 (concat rows)
  charCount `seq` pure rows

-- Convert the map to a [(y,x)] array
treesList :: [[Char]] -> [(Int, Int)]
treesList map = [(y,x) | (y, row) <- zip [0..] map
                        , (x, c) <- zip [0..] row
                        , c == '#']

calculateSquares :: [[Char]] -> Int
calculateSquares map = calcSquares trees 1 0 
    where
    trees = treesList map

    treesSet = (Set.fromList trees)
    maxCoord = (maximum (concatMap (\(y, x) -> [y, x]) trees))

    calcSquares :: [(Int, Int)] -> Int -> Int -> Int
    calcSquares [] _ _ = 0
    calcSquares ((y, x) : restTrees) size rotation
        | size >= maxCoord = calcSquares restTrees 1 0 -- If x+1 is greater then the biggest coord current tree is done because the smallest rotation x is always x+1 
        | rotation == size - 1 = isTree + calcSquares sameTreeList (size + 1) 0 -- All rotations for the current size for this tree tested: next size 
        | otherwise = isTree + calcSquares sameTreeList size (rotation + 1)
        where 
        sameTreeList = ((y, x) : restTrees)
        -- Coordinates
        -- The top left (current tree) is fixed, the others wander based on the rotation
        tl = (y,x)
        tr = (y+rotation, x+size-rotation)
        bl = (y+size-rotation, x-rotation)
        br = (y+size, x+size-2*rotation)
        -- Check if selected trees make a square
        isTree = if Set.member tl treesSet && Set.member tr treesSet && Set.member br treesSet && Set.member bl treesSet then trace ("Square found: " ++ show tl ++ show tr ++ show bl ++ show br ++ show size ++ show rotation) 1 else 0

main :: IO ()
main = do
  args <- getArgs
  case args of
    (file : _) -> do
      map <- readMap file
      print (calculateSquares map)
    [] -> putStrLn "Usage: program <filename>"