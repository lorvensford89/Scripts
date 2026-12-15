#!/bin/bash

if [ "$#" -ne 3 ]; then
    echo "ERROR: 3 parameters required. Example: main.sh az az.az 3Mb" >&2
    exit 1
fi

# Parameter 1 is a list of English alphabet letters used in folder names (no more than 7 characters).
if ! [[ "$1" =~ ^[a-zA-Z]{1,7}$ ]]; then
    echo "ERROR: Parameter 1 (\"$1\") must contain 1-7 English letters." >&2
    exit 1
fi

# Parameter 2 — the list of English alphabet letters used in the file name and extension (no more than 7 characters for the name, no more than 3 characters for the extension).
if ! [[ "$2" =~ ^[a-zA-Z]{1,7}\.[a-zA-Z]{1,3}$ ]]; then
    echo "ERROR: Parameter 2 (\"$2\") must have a filename (1-7 letters) and extension (1-3 letters)." >&2
    exit 1
fi

# Parameter 3 — file size (in megabytes, but not more than 100).
# Whole number, optionally followed by MB (any case), e.g. 3, 3Mb, 3MB.
if ! [[ "$3" =~ ^[0-9]+([mM][bB])?$ ]]; then
    echo "ERROR: Parameter 3 (\"$3\") must be a whole number of megabytes, for example 3Mb." >&2
    exit 1
fi

# Removing the optional MB suffix. 10# reads the number as decimal, so "08" is 8, not an octal error.
SIZE=$((10#${3%[mM][bB]}))

if (( SIZE < 1 || SIZE > 100 )); then
    echo "ERROR: Parameter 3 (\"$3\") must be between 1 and 100 MB." >&2
    exit 1
fi