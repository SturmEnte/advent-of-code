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

countOf :: Char -> [Char] -> Int
countOf _ [] = 0
countOf c (x:xs)
    | c == x    = 1 + countOf c xs
    | otherwise = countOf c xs

countColors :: [Char] -> [Int]
countColors chars =
    [ countOf 'r' chars
    , countOf 'o' chars
    , countOf 'y' chars
    , countOf 'g' chars
    , countOf 'b' chars
    , countOf 'v' chars
    ]

decreaseN :: [Int] -> Int -> [Int]
decreaseN list index = decreaseHelper list index 0
  where
    decreaseHelper :: [Int] -> Int -> Int -> [Int]
    decreaseHelper [] _ _ = []
    decreaseHelper (x:xs) index n = if index == n 
                                      then (x - 1) : xs
                                      else x : decreaseHelper xs index (n + 1)

calculateMaxDistance :: [Int] -> Int -> Int
calculateMaxDistance [0, 0, 0, 0, 0, 0] _ = 0
calculateMaxDistance availableColors position = calcDistance (bestColor availableColors position 0) position + calculateMaxDistance (decreaseN availableColors (bestColor availableColors position 0)) (bestColor availableColors position 0)
    where
    calcDistance :: Int -> Int -> Int
    calcDistance dest pos
        | dest == pos = 6 -- Wrap around
        | dest > pos = dest - pos -- Difference
        | dest < pos = (6 - pos) + dest -- Difference from pos to 0 + Difference from 0 to Destination
    -- Find the color with the highest distance
    bestColor :: [Int] -> Int -> Int -> Int
    bestColor availableColors pos n =
      if availableColors !! (pos - n) > 0
        then pos - n
        else if (pos - n) == 0
          then bestColor availableColors pos (pos - 5)
          else bestColor availableColors pos (n + 1)

main :: IO ()
main = do
  args <- getArgs
  case args of
    (file : _) -> do
      chars <- readFirstLineChars file
      print (calculateMaxDistance (countColors chars) 0)
    [] -> putStrLn "Usage: program <filename>"