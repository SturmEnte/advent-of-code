import System.Environment (getArgs)
import System.IO (IOMode (ReadMode), hGetContents', hSetEncoding, utf8, withFile)

import Text.Regex.TDFA
import Numeric (showOct)
import Data.Char (isDigit)
import qualified Data.Set as Set

-- Ablauf
-- 1. Bei 0 anfangen mit tiefe 0
-- 2. Dann führe ich auf der Zahl alle Operationen aus
-- 3. Für jedes Ergebnis einer Operation:
--    Packe das Ergebnis in die Liste der bekannten Zahlen und gehe mit dem Ergebnis zu 2 mit der aktuellen Tiefe + 1 wenn die Tiefe noch nicht 2 ist
-- 4. Am Ende alle Zahlen in der Liste summieren

data Operation
  = Num Char
  | Mul Int
  | Div Int
  | Rplc Char Char
  | Oct
  | Bksp
  deriving (Eq, Ord, Show)

apply :: Operation -> Int -> Int
apply (Num n)    x = if x == 0 then read [n] else read (show x ++ [n])
apply (Mul n)    x = x * n
apply (Div n)    x = x `div` n
apply (Rplc a b) x = read (map (\c -> if c == a then b else c) (show x))
apply Oct        x = read (showOct x "")
apply Bksp       x = if init (show x) == "" then 0 else read (init (show x))

parseOp :: String -> Maybe Operation
parseOp tok = case tok of
  ('*' : n)  -> Just (Mul (read n))
  ('/' : n)  -> Just (Div (read n))
  "oct"      -> Just Oct
  "bksp"     -> Just Bksp
  [c] | isDigit c -> Just (Num c)
  _ -> case tok =~ "^([0-9])->([0-9])$" :: [[String]] of
          [[_, [a], [b]]] -> Just (Rplc a b)
          _               -> Nothing

solve :: String -> Int
solve input = sum (tryOps (Set.singleton 0) operations 0 0)
  where
  tokens :: [String]
  tokens = [g | [_, g] <- input =~ "\\[([^]]+)\\]" :: [[String]]]

  operations :: [Operation]
  operations = [op | t <- tokens, Just op <- [parseOp t]]

  tryOps :: Set.Set Int -> [Operation] -> Int -> Int -> Set.Set Int
  tryOps known [] _ _ = known
  tryOps known _ _ 3 = known
  tryOps known (op:ops) n depth = 
    let val = apply op n
        known1 = Set.insert val known                   -- val aufnehmen
        known2 = tryOps known1 operations val (depth+1) -- für val alle Operationen testen
        in tryOps known2 ops n depth                    -- restliche ops mit dem neuen Set aus val
          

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
      case ls of
        []        -> putStrLn "Datei ist leer"
        (first:_) -> do
          print (solve first)
        -- 
    [] -> putStrLn "Usage: program <filename>"