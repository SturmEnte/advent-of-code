-- Ablauf

import Data.List (foldl')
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

-- Safe accessing of indexes
atYX :: [[a]] -> Int -> Int -> Maybe a
atYX list y x = if length (list) > y && length (list !! y) > x
                    then Just ((list !! y) !! x)
                    else Nothing

calculateSquares :: [[Char]] -> Int
calculateSquares map = allSquares map 0 0 1 
    where 
    allSquares :: [[Char]] -> Int -> Int -> Int -> Int
    allSquares map y x size
        | tl == Nothing = 0 -- End of map
        | tr == Nothing && atYX map y (x+1) == Nothing = allSquares map (y+1) 0 1 -- Row done, check next row
        | tr == Nothing = allSquares map y (x+1) 1 -- x done, check next x
        | areAllTrees = 1 + allSquares map y x (size+1)
        | otherwise = allSquares map y x (size+1)
        where
        tl = atYX map y x
        tr = atYX map y (x+size)
        bl = atYX map (y+size) x
        br = atYX map (y+size) (x+size)
        areAllTrees = (tl == Just '#') && (tr == Just '#') && (bl == Just '#') && (br == Just '#')

main :: IO ()
main = do
  args <- getArgs
  case args of
    (file : _) -> do
      map <- readMap file
      print (calculateSquares map)
    [] -> putStrLn "Usage: program <filename>"