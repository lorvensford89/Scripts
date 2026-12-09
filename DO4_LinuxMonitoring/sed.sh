#!/bin/bash

PHRASE="This is a test"
echo "$PHRASE" | sed -e 's/This/That/; s/test/another test/'

