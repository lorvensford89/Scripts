#!/bin/bash

: 'Write a bash script. The script should output the following information:

HOSTNAME = network name
TIMEZONE = time zone as: America/New_York UTC -5 (time zone must be taken from the system and be correct for the current location)
USER = current user who ran the script
OS = type and version of operating system
DATE = current time as: 12 May 2020 12:24:36
UPTIME = system uptime
UPTIME_SEC = system uptime in seconds
IP = _ip address of the machine on any of the network interfaces
MASK = network mask of any of the network interfaces as: xxx.xxx.xxx.xxx.
GATEWAY = default gateway ip
RAM_TOTAL = main memory size in GB with an accuracy of three decimal places as: 3.125 GB
RAM_USED = used memory size in GB with an accuracy of three decimal places
RAM_FREE = free memory size in GB, with an accuracy of three decimal places
SPACE_ROOT = root partition size in MB, with an accuracy of two decimal places, as 254.25 MB
SPACE_ROOT_USED = size of used space of the root partition in MB, with an accuracy of two decimal places
SPACE_ROOT_FREE = size of free space of the root partition in MB, with an accuracy of two decimal places

After outputting the values, suggest writing the data to a file (ask the user to answer Y/N).
Responses Y and y are considered positive, all others - negative.

If the user agrees, create a file in the current directory containing the information that had been outputted. The file name must looks like: DD_MM_YY_HH_MM_SS.status (The time in the file name must indicate when the data was saved).'


#!/bin/bash

source "$(dirname "$0")/info.sh"

# Message: if "ipcalc" is not installed
if ! command -v ipcalc > /dev/null; then
    echo "ERROR: ipcalc is not installed. Run: sudo apt install ipcalc"
    exit 1
fi

if [[ $# -ne 0 ]]; then
    echo "ERROR: The script runs without parameters."
    exit 1
fi

OUTPUT=$(print_information)
echo "$OUTPUT"

echo
read -p "Write the data into a file? (Y/N): " answer
if [[ "$answer" =~ ^[Yy]$ ]]; then
    file_name="$(date +"%d_%m_%y_%H_%M_%S").status"
    echo "$OUTPUT" > "$file_name"
fi