-- Ablauf
-- 1. Datei als 2D Char Liste "Map" einlesen
-- 2. Map in [(y,x)] Liste von Bäumen umwandeln
-- 3. Liste von Bäumen in UArray umwandeln, um mit O(n) zu überprüfen ob ein Baum existiert an einer bestimmten Coordinate
-- 4. Größte X oder Y Koordiante ermitteln
-- 5. Für jeden Baum aus der Bäume Liste für jede Size für jede Rotation überprüfen ob ein Quadrat existiert bis es sinnvolle rotations-größen Kombination mehr gibt
--    Immer wenn ein Quadrat existiert + 1 rechnen

import Data.Array.Unboxed (UArray, listArray, (!))
import System.Environment (getArgs)
import System.IO (IOMode (ReadMode), hGetContents', hSetEncoding, utf8, withFile)

-- Convert the map to a [(y,x)] array
treesList :: [[Char]] -> [(Int, Int)]
treesList map = [(y,x) | (y, row) <- zip [0..] map
                        , (x, c) <- zip [0..] row
                        , c == '#']

calculateSquares :: [[Char]] -> Int
calculateSquares treeMap = calcSquares trees 1 0 
    where
    trees = treesList treeMap

    maxX = maximum [x | (_, x) <- trees]
    maxY = maximum [y | (y, _) <- trees]

    h = length treeMap
    w = length (head treeMap)
    arr :: UArray (Int, Int) Bool
    arr = listArray ((0,0), (h-1, w-1)) (map (== '#') (concat treeMap))
  
    calcSquares :: [(Int, Int)] -> Int -> Int -> Int
    calcSquares [] _ _ = 0
    calcSquares ((y, x) : restTrees) size rotation
        | x > maxX - 1 || y > maxY - size = calcSquares restTrees 1 0 -- All sensible size and rotation combinations have been checked for this tree
        | snd bl < 0 || rotation == size = calcSquares sameTreeList (size + 1) 0 -- All sensible rotations for the current size for this tree tested: next size | stop rotating if: bottom left gets negative (also prevents bottom right from getting negative) or if all rotations for that size were tested
        | snd tr > maxX = calcSquares sameTreeList size (x + size - maxX) -- Skip to the first rotation for which the top right is not >maxX  
        | otherwise = isTree + calcSquares sameTreeList size (rotation + 1)
        where 
        sameTreeList = (y, x) : restTrees
        -- Coordinates
        -- The top left (current tree) is fixed, the others wander based on the rotation
        tr = (y+rotation, x+size-rotation)
        bl = (y+size-rotation, x-rotation)
        br = (y+size, x+size-2*rotation)
        -- Check if selected trees make a square
        isTree = if arr ! tr && arr ! br && arr ! bl then 1 else 0

readMap :: FilePath -> IO [[Char]]
readMap path = withFile path ReadMode $ \handle -> do
  hSetEncoding handle utf8
  lines <$> hGetContents' handle

main :: IO ()
main = do
  args <- getArgs
  case args of
    (file : _) -> do
      map <- readMap file
      print (calculateSquares map)
    [] -> putStrLn "Usage: program <filename>"