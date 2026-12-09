#!/bin/bash

echo "My name is EL" | awk '{ $4="Adam"; print $0 }'