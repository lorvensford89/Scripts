#!/bin/bash
# Project 4: Linux monitoring — Part 1. File generator (improved version of main.sh)
#
# Usage: main01.sh <abs_path> <n_folders> <folder_letters> <n_files> <name.ext letters> <size>kb
# Example: main01.sh /opt/test 4 az 5 az.az 3kb
#
# Parameter 1 — absolute path of an existing, writable directory.
# Parameter 2 — number of subfolders to create.
# Parameter 3 — letters used in folder names (1-7 English letters).
# Parameter 4 — number of files in each created folder.
# Parameter 5 — letters for file name (1-7) and extension (1-3), e.g. az.az
# Parameter 6 — file size in KB, 1..100, optional "kb" suffix (e.g. 3kb).
#
# Names use every given letter at least once, keep their order, are at least
# 4 letters long and end with _DDMMYY. The script stops when only 1GB is left
# free on "/". Every created folder and file is written to a log file.

set -u

readonly MIN_FREE_KB=$((1024 * 1024)) # 1 GB
readonly MAX_NAME_LEN=240             # stay below the 255-byte filename limit
readonly DATE_SUFFIX="$(date +%d%m%y)"
readonly SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly LOG_FILE="${SCRIPT_DIR}/main01_$(date +%d%m%y_%H%M%S).log"

die() {
    echo "ERROR: $*" >&2
    exit 1
}

usage() {
    echo "Usage: $0 <abs_path> <n_folders> <folder_letters> <n_files> <name.ext> <size>kb" >&2
    echo "Example: $0 /opt/test 4 az 5 az.az 3kb" >&2
    exit 1
}

# ---------------------------------------------------------------- validation
validate() {
    [[ $# -eq 6 ]] || { echo "ERROR: 6 parameters required, got $#." >&2; usage; }

    [[ "$1" == /* ]] || die "Parameter 1 (\"$1\") is not an absolute path."
    [[ -d "$1" ]] || die "Parameter 1 (\"$1\") is not an existing directory."
    [[ -w "$1" ]] || die "Parameter 1 (\"$1\") is not writable."

    [[ "$2" =~ ^[1-9][0-9]*$ ]] || die "Parameter 2 (\"$2\") must be a positive integer."
    [[ "$3" =~ ^[a-zA-Z]{1,7}$ ]] || die "Parameter 3 (\"$3\") must contain 1-7 English letters."
    [[ "$4" =~ ^[1-9][0-9]*$ ]] || die "Parameter 4 (\"$4\") must be a positive integer."
    [[ "$5" =~ ^[a-zA-Z]{1,7}\.[a-zA-Z]{1,3}$ ]] ||
        die "Parameter 5 (\"$5\") must be name.ext: 1-7 letters, a dot, 1-3 letters."

    [[ "${6,,}" =~ ^([0-9]+)(kb)?$ ]] ||
        die "Parameter 6 (\"$6\") must be a whole number of KB, e.g. 3kb."
    local size=$((10#${BASH_REMATCH[1]}))
    ((size >= 1 && size <= 100)) || die "Parameter 6 (\"$6\") must be between 1 and 100 KB."
}

# ---------------------------------------------------------- name generation
# Fills the global array NAMES with up to $2 unique names built from the
# letters in $1. Every letter appears at least once, order is kept, and the
# name is at least 4 characters long. Extra characters are spread over the
# letters (all compositions), so names stay short even for large counts.
NAMES=()

repeat_char() { # repeat_char <char> <count>
    local s
    printf -v s '%*s' "$2" ''
    printf '%s' "${s// /$1}"
}

_compose() { # _compose <letters> <index> <remaining extra> <prefix> <need>
    local letters=$1 idx=$2 rem=$3 prefix=$4 need=$5
    local n=${#letters} ch=${letters:idx:1} c
    ((${#NAMES[@]} >= need)) && return
    if ((idx == n - 1)); then
        NAMES+=("${prefix}$(repeat_char "$ch" $((rem + 1)))")
        return
    fi
    for ((c = 0; c <= rem; c++)); do
        _compose "$letters" $((idx + 1)) $((rem - c)) "${prefix}$(repeat_char "$ch" $((c + 1)))" "$need"
        ((${#NAMES[@]} >= need)) && return
    done
}

generate_names() { # generate_names <letters> <count>
    local letters=$1 need=$2 n=${#1}
    local extra=$((n < 4 ? 4 - n : 0))
    NAMES=()
    while ((${#NAMES[@]} < need)); do
        ((n + extra > MAX_NAME_LEN)) &&
            die "Cannot build $need unique names from \"$letters\" within $MAX_NAME_LEN characters."
        _compose "$letters" 0 "$extra" "" "$need"
        ((extra++))
    done
}

# ------------------------------------------------------------------ helpers
free_kb_root() {
    df -Pk / | awk 'NR == 2 { print $4 }'
}

enough_space() {
    (($(free_kb_root) > MIN_FREE_KB))
}

log_entry() { # log_entry <path> <size>
    printf '%s | %s | %s\n' "$1" "$(date '+%d.%m.%Y %H:%M:%S')" "$2" >>"$LOG_FILE"
}

# --------------------------------------------------------------------- main
main() {
    validate "$@"

    local base=${1%/} n_dirs=$2 dir_letters=$3 n_files=$4
    local file_letters=${5%%.*} ext_letters=${5#*.}
    [[ "${6,,}" =~ ^([0-9]+) ]]
    local size_kb=$((10#${BASH_REMATCH[1]}))
    [[ -z "$base" ]] && base="/"

    enough_space || die "Less than 1GB free on \"/\"; nothing created."

    # Generate extra candidates so names that already exist can be skipped.
    local existing
    existing=$(find "$base" -mindepth 1 -maxdepth 1 | wc -l)
    generate_names "$dir_letters" $((n_dirs + existing))
    local dir_names=("${NAMES[@]}")

    generate_names "$file_letters" "$n_files"
    local file_names=("${NAMES[@]}")
    # The extension may be at most 3 letters, so it is used exactly as given.
    local ext=$ext_letters

    : >"$LOG_FILE" || die "Cannot write log file \"$LOG_FILE\"."

    local made_dirs=0 made_files=0 name dir file
    for name in "${dir_names[@]}"; do
        ((made_dirs >= n_dirs)) && break
        dir="${base%/}/${name}_${DATE_SUFFIX}"
        [[ -e "$dir" ]] && continue

        enough_space || { echo "Stopped: only 1GB left on \"/\"."; break; }
        mkdir "$dir" || die "Cannot create folder \"$dir\"."
        log_entry "$dir" "-"
        ((made_dirs++))

        for name in "${file_names[@]}"; do
            if ! enough_space; then
                echo "Stopped: only 1GB left on \"/\"."
                break 2
            fi
            file="${dir}/${name}_${DATE_SUFFIX}.${ext}"
            head -c $((size_kb * 1024)) /dev/zero >"$file" || die "Cannot create file \"$file\"."
            log_entry "$file" "${size_kb}kb"
            ((made_files++))
        done
    done

    echo "Created $made_dirs folder(s) and $made_files file(s) in \"$base\"."
    echo "Log: $LOG_FILE"
}

main "$@"
