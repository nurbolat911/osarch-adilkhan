#!/usr/bin/env bash
set -euo pipefail

# Connects to one level of the Bandit game on OverTheWire.
# Usage: ./bandit.sh <level>

if [[ $# -ne 1 ]]; then
  echo "Usage: $0 <level>" >&2
  exit 1
fi

level="$1"

if [[ ! "$level" =~ ^[0-9]+$ ]]; then
  echo "Error: the level must be a number, got '$level'" >&2
  exit 1
fi

if (( 10#$level > 34 )); then
  echo "Error: the level must be between 0 and 34" >&2
  exit 1
fi

user="bandit${level}"
ssh "${user}@bandit.labs.overthewire.org" -p 2220
