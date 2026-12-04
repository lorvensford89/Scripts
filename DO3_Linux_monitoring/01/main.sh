#!/bin/bash

: '
Write a bash script. The script is run with one parameter. It is a text parameter.
The script outputs the value of the parameter.
If the parameter is a number, the script must output an invalid input message.'

source "$(dirname "$0")/check.sh"

if [[ $# -ne 1 ]]; then
    echo "ERROR: One parameter is required for running this script."
    exit 1
fi

if [[ -z "$1" ]]; then
    echo "ERROR: Parameter should not be empty."
    exit 1
fi

if is_number "$1"; then
    echo "ERROR: Parameter should not be a number."
    exit 1
fi

printf '%s\n' "$1"