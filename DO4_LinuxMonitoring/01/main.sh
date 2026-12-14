#!/bin/bash
# Project 4: Linux monitoring using Prometheus and Grafana

: 'Write a bash script. The script is run with 6 parameters. An example of running a script:
main.sh /opt/test 4 az 5 az.az 3kb

Parameter 1 is the absolute path.
Parameter 2 is the number of subfolders.
Parameter 3 is a list of English alphabet letters used in folder names (no more than 7 characters).
Parameter 4 is the number of files in each created folder.
Parameter 5 — the list of English alphabet letters used in the file name and extension (no more than 7 characters for the name, no more than 3 characters for the extension).
Parameter 6 — file size (in kilobytes, but not more than 100).

Folder and file names must only consist of the letters specified in the parameters and use each of them at least 1 time.
The length of this part of the name should be at least 4 characters, plus the script run date in DDMMYY format, separated by underscores, for example:
./aaaz_021121/, ./aaazzzz_021121

If az has been specified for a folder or a file name, there can be no inverse entry:
./zaaa_021121/ i.e. the order of the characters specified in the parameter must be maintained.

When the script runs in the location specified in parameter 1, the folders and files should be created in them with the appropriate names and sizes. The script should stop running if there is 1GB of free space left on the file system (in the / partition).

Make a log file with data on all created folders and files (full path, creation date, file size).'

echo "I am about to start"


if [ "$#" -ne 6 ]; then
    echo "ERROR: 6 parameters required."
    exit 1
fi

# Parameter 1 is the absolute path.
if [[ "$1" == /* ]]; then
    echo "Absolute path"
else
    echo "ERROR: \"$1\" is not an Absolute path."
    exit 1
fi

# Parameter 2 is the number of subfolders.
if ! [[ "$2" =~ ^(0|[1-9][0-9]*)$ ]]; then
    echo "ERROR: Parameter 2(\"$2\") should be a non-negative integer."
    exit 1
fi

# Parameter 3 is a list of English alphabet letters used in folder names (no more than 7 characters).
if ! [[ "$3" =~ ^[a-zA-Z]{1,7}$ ]]; then
    echo "ERROR: Parameter 3(\"$3\") must contain 1-7 English letters."
    exit 1
fi

# Parameter 4 is the number of files in each created folder.
if ! [[ "$4" =~ ^(0|[1-9][0-9]*)$ ]]; then
    echo "ERROR: Parameter 4(\"$4\") should be a non-negative integer."
    exit 1
fi


# Parameter 5 — the list of English alphabet letters used in the file name and extension (no more than 7 characters for the name, no more than 3 characters for the extension).
if ! [[ "$5" =~ ^[a-zA-Z]{1,7}\.[a-zA-Z]{1,3}$ ]]; then
    echo "ERROR: Parameter 5(\"$5\") must have a filename (1-7 letters) and extension (1-3 letters)."
    exit 1
fi


# Parameter 6 — file size (in kilobytes, but not more than 100).
if ! [[ "$6" =~ ^[0-9]+(\.[0-9]+)?$ ]]; then
    echo "ERROR: Parameter 6 (\"$6\") should be a non-negative number."
    exit 1
elif ! awk -v SIZE="$6" 'BEGIN { exit !(SIZE <= 100) }'; then
    echo "ERROR: Parameter 6 (\"$6\") must not exceed 100 KB."
    exit 1
fi