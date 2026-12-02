-- Ablauf
-- 1. Program (erste Zeile vom Input) als Char List einlesen
-- 2. Chars auf Zahlen von 0 bis 5 mapen (0:r, 1:o, 2:y, 3:g, 4:b, 5:v)
-- 3. Berechnen von der insgesamt Distanz durch Addition von allen Teildistanzen
-- 4. Mit der ersten Zahl anfangen bei Position 0, dann Rekursiv aufrufen mit Rest des Programs und der ersten Zahl aus neuer Position; Das für die gesamte Liste
-- 4. Distanz ausgeben

import System.Environment (getArgs)

-- Reads the first line of the file and splits it into chars
readFirstLineChars :: FilePath -> IO [Char]
readFirstLineChars file = do
  contents <- readFile file
  pure (takeWhile (`notElem` "\r\n") contents)

mapCharsToInts :: [Char] -> [Int]
mapCharsToInts [] = []
mapCharsToInts chars = mapChar (head chars) : mapCharsToInts (tail chars)
    where
    mapChar :: Char -> Int
    mapChar char
        | char == 'r' = 0
        | char == 'o' = 1
        | char == 'y' = 2
        | char == 'g' = 3
        | char == 'b' = 4
        | char == 'v' = 5
        | otherwise = -1

calculateTotalDistance :: [Int] -> Int -> Int
calculateTotalDistance [] _ = 0
calculateTotalDistance program position = calcDistance (head program) position + calculateTotalDistance (tail program) (head program)
    where
    calcDistance :: Int -> Int -> Int
    calcDistance dest pos
        | dest == pos = 6 -- Wrap around
        | dest > pos = dest - pos -- Difference
        | dest < pos = (6 - pos) + dest -- Difference from pos to 0 + Difference from 0 to Destination

main :: IO ()
main = do
  args <- getArgs
  case args of
    (file : _) -> do
      chars <- readFirstLineChars file
      print (calculateTotalDistance (mapCharsToInts chars) 0)
    [] -> putStrLn "Usage: program <filename>"