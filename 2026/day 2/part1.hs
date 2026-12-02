-- Ablauf
-- 1. Program (erste Zeile vom Input) als Char List einlesen
-- 2. Chars auf Zahlen von 0 bis 5 mapen (0:r, 1:o, 2:y, 3:g, 4:b, 5:v)
-- 3. Berechnen von der insgesamt Distanz durch Addition von allen Teildistanzen
-- 4. Mit dem aktuellen Ziel anfangen bei Position 0, dann Rekursiv aufrufen mit Rest des Programs und dem aktuellen Ziel aus neuer Position; Das für die gesamte Liste
-- 5. Distanz ausgeben

import System.Environment (getArgs)

-- Reads the first line of the file and splits it into chars
readFirstLineChars :: FilePath -> IO [Char]
readFirstLineChars file = do
  contents <- readFile file
  pure (takeWhile (`notElem` "\r\n") contents)

mapCharsToInts :: [Char] -> [Int]
mapCharsToInts chars = [mapChar c | c <- chars]
    where
    mapChar :: Char -> Int
    mapChar 'r' = 0
    mapChar 'o' = 1
    mapChar 'y' = 2
    mapChar 'g' = 3
    mapChar 'b' = 4
    mapChar 'v' = 5
    mapChar _   = -1

calculateTotalDistance :: [Int] -> Int -> Int
calculateTotalDistance [] _ = 0
calculateTotalDistance (destination : rest) position = calcDistance destination position + calculateTotalDistance rest destination
    where
    calcDistance :: Int -> Int -> Int
    calcDistance dest pos = (dest - pos - 1) `mod` 6 + 1

main :: IO ()
main = do
  args <- getArgs
  case args of
    (file : _) -> do
      chars <- readFirstLineChars file
      print (calculateTotalDistance (mapCharsToInts chars) 0)
    [] -> putStrLn "Usage: program <filename>"