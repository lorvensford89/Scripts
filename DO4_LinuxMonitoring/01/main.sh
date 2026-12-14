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

# Extract file name and extension letters.
FILE_LETTERS="${5%%.*}"
EXTENSION="${5#*.}"

# Convert file size from KB to an integer.
SIZE=$((10#${6%[kK][bB]}))

# Current date.
DATE=$(date +%d%m%y)

# Log file.
LOG_FILE="$(dirname "$0")/creation.log"
: > "$LOG_FILE"

# Generate folder and file names.
generate_name() {
    local letters="$1"
    local counter="$2"
    local name="$letters"
    local last_letter="${letters: -1}"

    # Ensure minimum length of four characters.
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

# Check available disk space on the root partition.
check_disk_space() {
    local required_kb="$1"
    local available_kb

    available_kb=$(df -Pk / | awk 'NR == 2 {print $4}')

    if (( available_kb - required_kb < 1048576 )); then
        echo "ERROR: Less than 1GB of free space would remain."
        exit 1
    fi
}

# Write information to the log.
write_log() {
    local path="$1"
    local size="$2"
    local creation_date

    creation_date=$(date '+%d-%m-%Y %H:%M:%S')

    echo "$path | $creation_date | $size bytes" >> "$LOG_FILE"
}

# Create folders and files.
for ((i = 0; i < $2; i++)); do

    check_disk_space 0

    NAME=$(generate_name "$3" "$i")
    FOLDER="${NAME}_${DATE}"

    if ! mkdir "$1/$FOLDER"; then
        echo "ERROR: Could not create folder $1/$FOLDER." >&2
        exit 1
    fi

    echo "Created folder: $1/$FOLDER"

    # Create files inside the folder.
    for ((j = 0; j < $4; j++)); do

        check_disk_space "$SIZE"

        FILE_NAME=$(generate_name "$FILE_LETTERS" "$j")
        FILE_NAME="${FILE_NAME}_${DATE}.${EXTENSION}"

        dd if=/dev/zero \
            of="$1/$FOLDER/$FILE_NAME" \
            bs=1K count="$SIZE" status=none

        echo "Created file: $1/$FOLDER/$FILE_NAME"

        FILE_SIZE=$(stat -c %s "$1/$FOLDER/$FILE_NAME")

        write_log "$1/$FOLDER/$FILE_NAME" "$FILE_SIZE"

    done

    # Log folder information after creating its files.
    FOLDER_SIZE=$(du -sb "$1/$FOLDER" | awk '{print $1}')

    write_log "$1/$FOLDER" "$FOLDER_SIZE"

done

echo "All operations completed successfully."
echo "Log file: $LOG_FILE"
