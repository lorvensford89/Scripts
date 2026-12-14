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

source "$(dirname "$0")/validation.sh"

generate_name() {
    local letters="$1"
    local counter="$2"
    local name="$letters"
    local last_letter="${letters: -1}"

    # Ensure minimum length of four(4) characters
    while (( ${#name} < 4 )); do
        name+="$last_letter"
    done

    # Generate a different name for each iteration.
    local i
    for ((i = 0; i < counter; i++)); do
        name+="$last_letter"
    done

    echo "$name"
}

FILE_LETTERS="${5%%.*}"
EXTENSION="${5#*.}"

DATE=$(date +%d%m%y)
for ((i = 0; i < $2; i++)); do
    NAME=$(generate_name "$3" "$i")
    FOLDER="${NAME}_${DATE}"
    mkdir "$1/$FOLDER"

    for ((j = 0; j < $4; j++)); do
        FILE_NAME=$(generate_name "$FILE_LETTERS" "$j")
        FILE_NAME="${FILE_NAME}_${DATE}.${EXTENSION}"

        dd if=/dev/zero of="$1/$FOLDER/$FILE_NAME" bs=1K count="$SIZE" status=none

        echo "Created: $1/$FOLDER/$FILE_NAME"
    done

    echo "Created: $1/$FOLDER"
done

