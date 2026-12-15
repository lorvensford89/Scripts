#!/bin/bash
# Project 4, Part 2: File system clogging

: 'Write a bash script. The script is run with 3 parameters. An example of running a script:
main.sh az az.az 3Mb

Parameter 1 is a list of English alphabet letters used in folder names (no more than 7 characters).
Parameter 2 the list of English alphabet letters used in the file name and extension (no more than 7 characters for the name, no more than 3 characters for the extension).
Parameter 3 — is the file size (in Megabytes, but not more than 100).

Folder and file names must only consist of the letters specified in the parameters and use each of them at least 1 time.
The length of this part of the name should be at least 5 characters, plus the script run date in DDMMYY format, separated by underscores, for example:
./aaazz_021121/, ./aaazzzz_021121

If az has been specified for a folder or a file name, there can be no inverse entry:
./zaaa_021121/ i.e. the order of the specified characters in the parameter must be maintained.

When running the script, file folders must be created in different (any, except paths containing bin or sbin) locations on the file system.
The number of subfolders is up to 100. The number of files in each folder is a random number (different for each folder). The script should stop running when there is 1GB of free space left on the file system (in the / partition).
Check the file system free space with df -h /.

Make a log file with data on all created folders and files (full path, creation date, file size).

At the end of the script, display the start time, end time and total running time of the script. Complete the log file with this data.'

# How the script works:
#
# 1. Check the 3 parameters (validation.sh) and save the start time.
#
# 2. Find the locations: every folder on the / file system that the script
#    can write to, except paths that contain "bin" (that also covers "sbin").
#    They are used in random order, each location once.
#
# 3. In each location, create a random number of folders (1-100).
#    Each folder gets a random number of files (1-100) that no other folder
#    in that location has. It is never more than what still fits above 1GB,
#    so the stop never cuts a folder short. Every file is parameter 3 MB.
#
# 4. Names: the given letters in the given order, each used at least once,
#    at least 5 letters, then _DDMMYY (and .extension for files).
#    Each next folder or file in the same place gets one more letter,
#    so names never repeat.
#
# 5. Before every folder and file, check the free space on / with df.
#    Stop when writing more would leave less than 1GB.
#    Ctrl+C stops the script cleanly too: an unfinished file is removed
#    and the summary is still shown.
#
# 6. Log every folder and file: full path | creation date | size in bytes.
#    A folder is logged as soon as it is created, before its files.
#    Each run is added to the end of the log (creation.log, next to the script).
#
# 7. At the end, show why the script stopped, df -h /, and the start time,
#    end time and total running time. Add those three lines to the log.
#
# Testing without filling the disk:
#   ROOT_DIR=/path/to/test/folder ./main.sh az az.az 1Mb
# creates folders only inside that test folder (the default is /),
# and a fake df placed first in PATH can report any free space.

source "$(dirname "$0")/validation.sh"

# Folder letters, file name letters and extension.
# SIZE (file size in MB, without the Mb suffix) was set by validation.sh.
FOLDER_LETTERS="$1"
FILE_LETTERS="${2%%.*}"
EXTENSION="${2#*.}"
FILE_SIZE_KB=$((SIZE * 1024))

# Current date.
DATE=$(date +%d%m%y)

# Start time. Seconds are used to calculate the running time at the end,
# the readable form is for the screen and the log.
START_SECONDS=$(date +%s)
START_TIME=$(date -d "@$START_SECONDS" '+%d-%m-%Y %H:%M:%S')

# Stop when less than 1GB of free space would be left on / (in KB, like df -k).
FREE_SPACE_LIMIT_KB=$((1024 * 1024))

# A little extra space counted for each file and folder, for the folder entry
# and the log line (in KB).
RESERVE_KB=8

# Up to 100 folders in each location, up to 100 files in each folder.
# This also keeps names short: at most about 120 characters (the limit is 255).
MAX_FOLDERS=100
MAX_FILES=100

# Where to look for locations. Leave it as / except for testing.
ROOT_DIR="${ROOT_DIR:-/}"

if [[ ! -d "$ROOT_DIR" ]]; then
    echo "ERROR: ROOT_DIR (\"$ROOT_DIR\") is not a directory." >&2
    exit 1
fi

# Log file next to the script, with its full path so it can be shown at the end.
# New runs are added to the end, so the log always lists everything Part 2 has
# created and Part 3 can clean all of it with the log.
LOG_FILE="$(cd "$(dirname "$0")" && pwd)/creation.log"

if ! { : >> "$LOG_FILE"; } 2>/dev/null; then
    echo "ERROR: Could not create the log file $LOG_FILE." >&2
    exit 1
fi

# Why the script stopped. Empty while it is still working.
STOP_REASON=""
FOLDERS_CREATED=0
FILES_CREATED=0

# Ctrl+C or kill: stop cleanly and still show the summary.
trap 'STOP_REASON="Interrupted (Ctrl+C or kill)."' INT TERM

# Build a name into NAME: the letters in their order, at least 5 characters,
# plus one more last letter for each counter step, so every name is different.
# It sets NAME instead of printing it, so no subshell is started for every file.
generate_name() {
    local letters="$1"
    local counter="$2"
    local last_letter="${letters: -1}"
    local i

    NAME="$letters"

    while (( ${#NAME} < 5 )); do
        NAME+="$last_letter"
    done

    for ((i = 0; i < counter; i++)); do
        NAME+="$last_letter"
    done
}

# Write one line to the log: full path | creation date | size in bytes.
write_log() {
    local path="$1"
    local creation_date

    # Current date and time (bash built-in, no date command needed).
    printf -v creation_date '%(%d-%m-%Y %H:%M:%S)T' -1

    echo "$path | $creation_date | $(stat -c %s "$path") bytes" >> "$LOG_FILE"
}

# Check the free space on / and set FITS to how many more files can be written
# before less than 1GB would be left. Each file is counted with the small reserve.
# $1 (optional): extra KB to keep aside first, for a new folder.
# If not even one file fits, set STOP_REASON and fail. Also fails after Ctrl+C.
check_space() {
    local extra_kb="${1:-0}"
    local free_kb

    [[ -n "$STOP_REASON" ]] && return 1

    # The "Available" column: the same value that df -h / shows as "Avail".
    free_kb=$(df -Pk / | awk 'NR == 2 {print $4}')

    if ! [[ "$free_kb" =~ ^[0-9]+$ ]]; then
        STOP_REASON="${STOP_REASON:-Could not read the free space with df.}"
        return 1
    fi

    FITS=$(( (free_kb - FREE_SPACE_LIMIT_KB - extra_kb) / (FILE_SIZE_KB + RESERVE_KB) ))

    if (( FITS < 1 )); then
        STOP_REASON="${STOP_REASON:-Only 1GB of free space is left on /.}"
        return 1
    fi

    return 0
}

# Set FILE_COUNT to a random number from 1 to $1 that no other folder in this
# location has yet (those numbers are in USED_COUNTS, like " 12 7 85 ").
# Fails if every number from 1 to $1 is already used here.
pick_file_count() {
    local max="$1"
    local number
    local -a unused=()

    for ((number = 1; number <= max; number++)); do
        if [[ "$USED_COUNTS" != *" $number "* ]]; then
            unused+=("$number")
        fi
    done

    (( ${#unused[@]} > 0 )) || return 1

    FILE_COUNT=${unused[RANDOM % ${#unused[@]}]}
}

# Fill LOCATIONS with every folder on the / file system that the script can
# write to, in random order, without paths that contain "bin" ("sbin" has it too).
# -xdev keeps find on the / file system, but it still lists the folders that
# other file systems are mounted on (/proc, /sys, /dev, /run, /mnt/c on WSL...).
# Comparing device numbers (%D) drops those folders as well.
find_locations() {
    local root_device entry

    root_device=$(stat -c %d "$ROOT_DIR")
    LOCATIONS=()

    while IFS= read -r -d '' entry; do
        if [[ "${entry%% *}" == "$root_device" ]]; then
            LOCATIONS+=("${entry#* }")
        fi
    done < <(find "$ROOT_DIR" -xdev -path '*bin*' -prune \
                -o -type d -writable -executable -printf '%D %p\0' 2>/dev/null | shuf -z)
}

# Create the folders and files, location after location,
# until 1GB of free space is left (or Ctrl+C).
fill_file_system() {
    local location folder file
    local folder_count folder_number file_number

    for location in "${LOCATIONS[@]}"; do

        # "/" becomes "", so paths start with "/name" and not "//name".
        location="${location%/}"

        # A random number of folders for this location.
        folder_count=$((RANDOM % MAX_FOLDERS + 1))

        # No folder in this location has files yet.
        USED_COUNTS=" "

        for ((folder_number = 0; folder_number < folder_count; folder_number++)); do

            # Only start a folder if it and at least one file fit,
            # so the script never leaves an empty folder at the end.
            check_space "$RESERVE_KB" || return

            generate_name "$FOLDER_LETTERS" "$folder_number"
            folder="$location/${NAME}_$DATE"

            # Already there from an earlier run today: its number of files
            # counts as used in this location, and the next name is taken.
            if [[ -e "$folder" ]]; then
                USED_COUNTS+="$(find "$folder" -maxdepth 1 -type f | wc -l) "
                continue
            fi

            # A random number of files that no other folder in this location has,
            # and no more than what still fits above 1GB, so the stop never cuts
            # a folder short. Near the end, when every number that still fits is
            # used here, go on to the next location (where none is used yet).
            pick_file_count $(( FITS < MAX_FILES ? FITS : MAX_FILES )) || continue 2

            if ! mkdir "$folder" 2>/dev/null; then
                echo "WARNING: Could not create $folder, skipping this location." >&2
                continue 2
            fi

            write_log "$folder"
            echo "Created folder: $folder"
            FOLDERS_CREATED=$((FOLDERS_CREATED + 1))
            USED_COUNTS+="$FILE_COUNT "

            for ((file_number = 0; file_number < FILE_COUNT; file_number++)); do

                # Checked again before every file, in case something else
                # on the system is using disk space at the same time.
                check_space || return

                generate_name "$FILE_LETTERS" "$file_number"
                file="$folder/${NAME}_$DATE.$EXTENSION"

                if ! dd if=/dev/zero of="$file" bs=1M count="$SIZE" status=none; then
                    # Never leave a half-written file behind.
                    rm -f "$file"
                    [[ -n "$STOP_REASON" ]] && return
                    echo "WARNING: Could not write $file, moving to the next folder." >&2
                    break
                fi

                write_log "$file"
                echo "Created file: $file"
                FILES_CREATED=$((FILES_CREATED + 1))
            done
        done
    done

    STOP_REASON="${STOP_REASON:-Every location was used before 1GB was left.}"
}

echo "Start time: $START_TIME"
echo "Filling the / file system until only 1GB of free space is left."

if check_space "$RESERVE_KB"; then
    echo "Looking for folders to write to in $ROOT_DIR ..."
    find_locations

    if (( ${#LOCATIONS[@]} == 0 )); then
        STOP_REASON="${STOP_REASON:-No folder found that the script can write to.}"
    else
        echo "Found ${#LOCATIONS[@]} locations."
        fill_file_system
    fi
fi

# The work is over: ignore Ctrl+C from here, so the summary and the log are always completed.
trap '' INT TERM

# End time and total running time.
END_SECONDS=$(date +%s)
END_TIME=$(date -d "@$END_SECONDS" '+%d-%m-%Y %H:%M:%S')
TOTAL_SECONDS=$((END_SECONDS - START_SECONDS))
printf -v RUNNING_TIME '%02d:%02d:%02d' \
    $((TOTAL_SECONDS / 3600)) $((TOTAL_SECONDS % 3600 / 60)) $((TOTAL_SECONDS % 60))

echo
echo "Stopped: $STOP_REASON"
echo "Folders created: $FOLDERS_CREATED, files created: $FILES_CREATED."
echo
df -h /
echo

{
    echo "Start time: $START_TIME"
    echo "End time: $END_TIME"
    echo "Total running time: $RUNNING_TIME ($TOTAL_SECONDS seconds)"
} | tee -a "$LOG_FILE"

echo "Log file: $LOG_FILE"

# 130 is the usual exit code after Ctrl+C.
if [[ "$STOP_REASON" == Interrupted* ]]; then
    exit 130
fi
