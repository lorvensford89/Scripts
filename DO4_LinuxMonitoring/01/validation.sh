#!/bin/bash

if [ "$#" -ne 6 ]; then
    echo "ERROR: 6 parameters required." >&2
    exit 1
fi

# Parameter 1 is the absolute path.
if [[ "$1" != /* ]]; then
    echo "ERROR: \"$1\" is not an absolute path." >&2
    exit 1
fi

if [[ ! -d "$1" ]]; then
    echo "ERROR: \"$1\" does not exist or is not a directory." >&2
    exit 1
fi

# The script creates folders inside it, so the current user needs write permission.
if [[ ! -w "$1" ]]; then
    echo "ERROR: No permission to write in \"$1\" (owner: $(stat -c %U "$1")). Choose another directory or run with sudo." >&2
    exit 1
fi

# Parameter 2 is the number of subfolders.
if ! [[ "$2" =~ ^[1-9][0-9]*$ ]]; then
    echo "ERROR: Parameter 2 (\"$2\") should be a positive integer." >&2
    exit 1
fi

# Parameter 3 is a list of English alphabet letters used in folder names (no more than 7 characters).
if ! [[ "$3" =~ ^[a-zA-Z]{1,7}$ ]]; then
    echo "ERROR: Parameter 3 (\"$3\") must contain 1-7 English letters." >&2
    exit 1
fi

# Parameter 4 is the number of files in each created folder.
if ! [[ "$4" =~ ^[1-9][0-9]*$ ]]; then
    echo "ERROR: Parameter 4 (\"$4\") should be a positive integer." >&2
    exit 1
fi

# Parameter 5 — the list of English alphabet letters used in the file name and extension (no more than 7 characters for the name, no more than 3 characters for the extension).
if ! [[ "$5" =~ ^[a-zA-Z]{1,7}\.[a-zA-Z]{1,3}$ ]]; then
    echo "ERROR: Parameter 5 (\"$5\") must have a filename (1-7 letters) and extension (1-3 letters)." >&2
    exit 1
fi

# Parameter 6 — file size (in kilobytes, but not more than 100).
# Whole number, optionally followed by KB (any case), e.g. 3, 3kb, 3KB.
if ! [[ "$6" =~ ^[0-9]+([kK][bB])?$ ]]; then
    echo "ERROR: Parameter 6 (\"$6\") must be a whole number of kilobytes, for example 3kb." >&2
    exit 1
fi

# Removing the optional KB suffix. 10# reads the number as decimal, so "08" is 8, not an octal error.
SIZE=$((10#${6%[kK][bB]}))

if (( SIZE < 1 || SIZE > 100 )); then
    echo "ERROR: Parameter 6 (\"$6\") must be between 1 and 100 KB." >&2
    exit 1
fi