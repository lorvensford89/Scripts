#!/bin/bash

echo "My name is EL" | awk '{ $4="Adam"; print $0 }'
awk 'BEGIN{ 
    x = 100 * 100 
    printf "The result is: %e\n", x
}'