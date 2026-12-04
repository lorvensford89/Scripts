#!/bin/bash

: '  Write a bash script. Use the script from Part 2 and remove the 
part where the data is saved to a file. The script is run with 4 
parameters. The parameters are numeric. From 1 to 6, for example:
script03.sh 1 3 4 5

Colour designations: (1 - white, 2 - red, 3 - green, 4 - blue, 5 - purple, 6 - black)

Parameter 1 is the background of the value names (HOSTNAME, TIMEZONE, USER etc.)
Parameter 2 is the font colour of the value names (HOSTNAME, TIMEZONE, USER etc.)
Parameter 3 is the background of the values (after the '=' sign)
Parameter 4 is the font colour of the values (after the '=' sign)

The font and background colours of one column must not match.
If matching values are entered, there must be a message describing the problem 
and offering to call the script again. After the message output, the program 
should exit correctly.
'

source "$(dirname "$0")/colors.sh"
source "$(dirname "$0")/info.sh"

# Message: if "ipcalc" is not installed
if ! command -v ipcalc > /dev/null; then
    echo "ERROR: ipcalc is not installed. Run: sudo apt install ipcalc"
    exit 1
fi

# The script is run with 4 parameters. The parameters are numeric, from 1 to 6.
if [[ "$#" -ne 4 ]]; then
    echo "ERROR: There should be four(4) arguments."
    exit 1
else 
    for parameter in "$@"; do
        if ! [[ "$parameter" =~ ^[1-6]$ ]]; then
            echo "The value of the arguments should be between 1 and 6 inclusively."
            exit 1
        fi 
    done
fi

# The font and background colours of one column must not match.
if [ "$1" -eq "$2" ] || [ "$3" -eq "$4" ]; then
    echo "ERROR: The font and background colours of one column must not match."
    echo "Run the script again. Example: $0 1 2 4 6"
    exit 1
fi


# Parameter 1 is the background of the value names (HOSTNAME, TIMEZONE, USER etc.)
# Parameter 2 is the font colour of the value names (HOSTNAME, TIMEZONE, USER etc.)
# Parameter 3 is the background of the values (after the '=' sign)
# Parameter 4 is the font colour of the values (after the '=' sign)
NAME_BG=$(get_background "$1")    
NAME_FG=$(get_font "$2")    
VALUE_BG=$(get_background "$3")   
VALUE_FG=$(get_font "$4")  

print_information