import System.Environment (getArgs)
import System.IO (IOMode (ReadMode), hGetContents', hSetEncoding, utf8, withFile)

import Text.Regex.TDFA
import Data.List (sort, nub)
import Control.Monad (replicateM)
import Numeric (showOct)
import Data.Char (isDigit)
import qualified Data.Set as Set

import Debug.Trace (trace)

-- Ablauf
-- Ich fang bei einer Zahl an wie bei 9.
-- Dann führe ich darauf alle Ops aus
-- Wenn das Ergebnis einer dieser Operationen noch nicht gefunden wurde und nicht länger als 4 zeichen ist (kleiner als 10000), kommt es in die Zahlenliste und auf dem Ergebnis wird wieder alles ausgeführt. Ansonsten passiert nichts mehr damit.
--
-- Das mache ich dann für alle Zahlen kombinationen die kleiner als 4 zeichen / 10000 sind, also im Beispiel 0, 9, 99, 999, 9999
-- Die Länge der Zahlenliste ist das Ergebnis

data Operation
  = Num Char
  | Mul Int
  | Div Int
  | Rplc Char Char
  | Oct
  | Bksp
  deriving (Eq, Ord, Show)

apply :: Operation -> Int -> Int
apply (Num n)    x = read (show x ++ [n])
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

permutationsOfLength :: [Char] -> Int -> [Int]
permutationsOfLength c l = map read (replicateM l c)

solve :: String -> Int
solve input = trace (show result) result
  where
  result = tryNums possibleStartingNumbers Set.empty

  tokens :: [String]
  tokens = [g | [_, g] <- input =~ "\\[([^]]+)\\]" :: [[String]]]

  numbers :: [Char]
  numbers = [c | [_, [c]] <- input =~ "\\[([0-9])\\]" :: [[String]]]

  possibleStartingNumbers :: [Int]
  possibleStartingNumbers = nub (permutationsOfLength numbers 1 ++ permutationsOfLength numbers 2 ++ permutationsOfLength numbers 3 ++ permutationsOfLength numbers 4)

  operations :: [Operation]
  operations = [op | t <- tokens, Just op <- [parseOp t]]

  tryNums :: [Int] -> Set.Set Int -> Int
  tryNums [] known = sum known
  tryNums (x:xs) known = tryNums xs newKnown
    where newKnown = Set.insert x (tryOps known operations x)

  tryOps :: Set.Set Int -> [Operation] -> Int -> Set.Set Int
  tryOps known [] _ = known
  tryOps known (op:ops) n = 
    let val = apply op n
    in if Set.member val known || val >= 10000
        then tryOps known ops n
        else
          let known1 = Set.insert val known          -- val aufnehmen
              known2 = tryOps known1 operations val  -- ab val weitermachen
          in tryOps known2 ops n                     -- restliche ops mit dem neuen Set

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