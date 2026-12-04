-- Ablauf
-- 1. Datei als 2D Liste von Chars einlesen
-- 2. Ergebnisse zusammen addieren von: Für jede Liste:
--  2.1. Chars int Colors umwandeln
--  2.3. Ermitteln wie viel Farben enthalten sind (ohne ?)
--      2.3.1. Wenn <= 1 dann Ergebnis 1
--      2.3.2. Sonst für jede Länge von Anzahl an Farben bis Wahr und dann Ergebnis Länge für die Wahr ist:
--          2.3.2.1. Liste von Color aufteilen in Listen von Länge n (auffüllen mit Wildcard / ?)
--          2.3.2.2. Wenn sich alle Teillisten zu einer Liste kombinieren lassen ohne überschreibungen: Aktuelle Länge Wahr
--                   Sonst nächste Länge testen

import qualified Data.Set as Set
import System.Environment (getArgs)
import System.IO (IOMode (ReadMode), hGetContents', hSetEncoding, utf8, withFile)

data Color
  = R
  | O
  | Y
  | G
  | B
  | V
  | Wildcard -- represents '?'
    deriving Ord

instance Eq Color where
  R       == R       = True
  O       == O       = True
  Y       == Y       = True
  G       == G       = True
  B       == B       = True
  V       == V       = True
  _       == Wildcard = True
  Wildcard == _       = True
  _       == _       = False

charToColor :: Char -> Color
charToColor 'r' = R
charToColor 'o' = O
charToColor 'y' = Y
charToColor 'g' = G
charToColor 'b' = B
charToColor 'v' = V
charToColor '?' = Wildcard

-- Calculates the shortest repeating pattern for given char list
srp :: [Color] -> Int
srp cl
    | dColors <= 1 = 1
    | otherwise = testLength dColors
    where
    -- The amount of different colors (excluding ?)
    isNotWildcard :: Color -> Bool
    isNotWildcard Wildcard = False
    isNotWildcard _ = True
    dColors = Set.size (Set.fromList (filter isNotWildcard cl))

    testLength :: Int -> Int
    testLength len = if compare (chunksOf len cl) [] then len else testLength (len+1)

    -- Splits list into lists of length n and fills with Wildcards
    chunksOf :: Int -> [Color] -> [[Color]]
    chunksOf _ [] = []
    chunksOf n xs = let (chunk, rest) = splitAt n xs
                        padded = chunk ++ replicate (n - length chunk) Wildcard
                    in padded : chunksOf n rest

    compare :: [[Color]] -> [Color] -> Bool
    compare [] _ = True
    compare (c : cx) combined
        | null combined = compare cx c
        | c == combined = compare cx (zipWith resolveColor combined c)
        | otherwise = False 
        where
        resolveColor :: Color -> Color -> Color
        resolveColor Wildcard fallback = fallback
        resolveColor known _ = known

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
      lines <- readInputFile file
      -- Run srp for each line and add together and print
      print (sum [srp (map charToColor line) | line <- lines])
    [] -> putStrLn "Usage: program <filename>"