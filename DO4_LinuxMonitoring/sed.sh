#!/bin/bash

PHRASE="This is a test"
echo "$PHRASE" | sed -e 's/This/That/; s/test/another test/'

# Using a file
echo
CONTENT=$(cat sed.txt)
echo "$CONTENT" | sed '2,3s/test/another test/'