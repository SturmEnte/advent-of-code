import System.Environment (getArgs)
import System.IO (IOMode (ReadMode), hGetContents', hSetEncoding, utf8, withFile)

import Text.Regex.TDFA
import Data.List (sort, nub)
import Control.Monad (replicateM)
import Numeric (showOct)
import Data.Char (isDigit)

import Debug.Trace (trace)

-- Ablauf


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

permutationsOfLength :: [Char] -> Int -> [String]
permutationsOfLength c l = (\k -> replicateM k c) l

permutationsOfLengthForOps :: [Operation] -> Int -> [[Operation]]
permutationsOfLengthForOps c l = (\k -> replicateM k c) l

solve :: String -> Int
solve input = trace (show result) (sum result)
    where
    result = sort (nub (combinations 0 []))

    tokens :: [String]
    tokens = [g | [_, g] <- input =~ "\\[([^]]+)\\]" :: [[String]]]

    numbers :: [Char]
    numbers = [c | [_, [c]] <- input =~ "\\[([0-9])\\]" :: [[String]]]

    operations :: [Operation]
    operations = [op | t <- tokens, Just op <- [parseOp t]]

    opPerms1 :: [[Operation]]
    opPerms1 = permutationsOfLengthForOps operations 1

    opPerms2 :: [[Operation]]
    opPerms2 = permutationsOfLengthForOps operations 2

    opPerms3 :: [[Operation]]
    opPerms3 = permutationsOfLengthForOps operations 3

    combinations :: Int -> [String] -> [Int]
    combinations 0 _ = 0 : (combinationsForNum 0 opPerms1 ++ combinationsForNum 0 opPerms2 ++ combinationsForNum 0 opPerms3 ++ combinations 1 (permutationsOfLength numbers 1))
    combinations 3 [] = []
    combinations len [] = combinations (len+1) (permutationsOfLength numbers (len+1))
    combinations 1 (x:xs) = num : (combinationsForNum num opPerms1 ++ combinationsForNum num opPerms2 ++ combinations 1 xs)
        where num = read x :: Int
    combinations 2 (x:xs) = num : (combinationsForNum num opPerms1 ++ combinations 2 xs)
        where num = read x :: Int
    combinations 3 (x:xs) = num : combinations 3 xs
        where num = read x :: Int

    compute :: Int -> [Operation] -> Int
    compute num [] = num
    compute num (op:ops) = compute (apply op num) ops

    combinationsForNum :: Int -> [[Operation]] -> [Int]
    combinationsForNum _ [] = [] 
    combinationsForNum num (ops:xs) = compute num ops : combinationsForNum num xs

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