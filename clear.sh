#!/usr/bin/env bash

matches=$(find . -type f \( -name "*.hi" -o -name "*.o" -o -name "*.out" \))

if [ -z "$matches" ]; then
  echo "No matching files found."
  exit 0
fi

echo "$matches"
read -r -p "Delete build files? [y/N] " reply

case "$reply" in
  [yY]|[yY][eE][sS])
    find . -type f \( -name "*.hi" -o -name "*.o" -o -name "*.out" \) -delete
    echo "Deleted."
    ;;
  *)
    echo "Cancelled."
    exit 1
    ;;
esac