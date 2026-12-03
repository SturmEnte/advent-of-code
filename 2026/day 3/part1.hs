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
calculateSquares map = allSquares trees 1 
    where
    trees = treesList map

    treesSet = (Set.fromList trees)
    maxCoord = (maximum (concatMap (\(y, x) -> [y, x]) trees))

    allSquares :: [(Int, Int)] -> Int -> Int
    allSquares [] _ = 0
    allSquares ((y, x) : restTrees) size
        | x + size >= maxCoord = isTree + allSquares restTrees 1 -- If a size increase would cause or has caused that the offset coordinates are larger then the largest x or y coordinate, then the current tree is done and the next shoudl be checked
        | otherwise = isTree + allSquares ((y, x) : restTrees) (size + 1)
        where isTree = if (Set.member (y, x + size) treesSet) && Set.member (y + size, x) treesSet && Set.member (y + size, x + size) treesSet then 1 else 0

main :: IO ()
main = do
  args <- getArgs
  case args of
    (file : _) -> do
      map <- readMap file
      print (calculateSquares map)
    [] -> putStrLn "Usage: program <filename>"