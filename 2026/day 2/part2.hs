-- Ablauf
-- 1. Program (erste Zeile vom Input) als Char List einlesen
-- 2. Liste erstellen, die Anzahl von verbleibenden Farben enthält (0:r, 1:o, 2:y, 3:g, 4:b, 5:v)
-- 3. Berechnen von der insgesamt Distanz durch Addition von allen Teildistanzen
-- 4. Für jede Teildistanz:
--      1. Nächst beste Position aus verbleibenden Farben und aktueller Position ermitteln
--      2. Mit dieser Position Distanz berechnen und calculateMaxDistance rekursiv aufrufen mit der besten Position als neuer Position und mit verbleibenden Farben um 1 verringert für die entsprechende Farbe/Position

import System.Environment (getArgs)

-- Reads the first line of the file and splits it into chars
readFirstLineChars :: FilePath -> IO [Char]
readFirstLineChars file = do
  contents <- readFile file
  pure (takeWhile (`notElem` "\r\n") contents)

-- Return occurrences of the input Char in the input Char list
countOf :: Char -> [Char] -> Int
countOf _ [] = 0
countOf c (x:xs)
    | c == x = 1 + countOf c xs
    | otherwise = countOf c xs

-- Create a list of occurrences for each color from a program
countColors :: [Char] -> [Int]
countColors chars =
    [ countOf 'r' chars
    , countOf 'o' chars
    , countOf 'y' chars
    , countOf 'g' chars
    , countOf 'b' chars
    , countOf 'v' chars
    ]

-- Decrease the value at the index by 1
-- Returns the list unchanged if the index can't be found 
decreaseN :: [Int] -> Int -> [Int]
decreaseN list index = decreaseHelper list index 0
  where
    decreaseHelper :: [Int] -> Int -> Int -> [Int]
    decreaseHelper [] _ _ = []
    decreaseHelper (x:xs) index n = if index == n 
                                      then (x - 1) : xs
                                      else x : decreaseHelper xs index (n + 1)

-- Only works if the input list has a length of exactly 6!
calculateMaxDistance :: [Int] -> Int -> Int
calculateMaxDistance [0, 0, 0, 0, 0, 0] _ = 0
calculateMaxDistance availableColors position = calcDistance best position + calculateMaxDistance (decreaseN availableColors best) best
    where
    calcDistance :: Int -> Int -> Int
    calcDistance dest pos = (dest - pos - 1) `mod` 6 + 1
    -- Find the color with the highest distance by checking every position to the left of the given position starting with 0 (same position)
    best = bestColor availableColors position 0
    -- Does not compute if the input list is [0, 0, 0, 0, 0, 0]
    bestColor :: [Int] -> Int -> Int -> Int
    bestColor availableColors pos offset
      | availableColors !! curr > 0 = curr
      | otherwise = bestColor availableColors pos (offset + 1)
      where curr = (pos - offset) `mod` 6 -- Calculate current position

main :: IO ()
main = do
  args <- getArgs
  case args of
    (file : _) -> do
      chars <- readFirstLineChars file
      print (calculateMaxDistance (countColors chars) 0)
    [] -> putStrLn "Usage: program <filename>"