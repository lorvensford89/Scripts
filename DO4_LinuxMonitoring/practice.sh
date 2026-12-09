#!/bin/bash

for value in "0" "5" "42" "007" "-5" "5.5" "abc" ""; do
    if [[ "$value" =~ ^(0|[1-9][0-9]*)$ ]]; then
        echo "$value -> valid non-negative integer"
    else
        echo "$value -> NOT valid"
    fi
done

