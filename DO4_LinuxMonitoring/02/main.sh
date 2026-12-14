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

# What the script has to do (differences from Part 1 marked with *):
#
# 1. Validate the 3 parameters (validation.sh).
#    * Only 3 parameters: no path, no folder count, no file count.
#    * Size is in MB (e.g. 3Mb), not KB, and at most 100.
#
# 2. Save the start time.
#
# 3. Pick locations for the folders.
#    * Anywhere on the file system the script can write to,
#      but never a path that contains "bin" or "sbin".
#
# 4. Create up to 100 folders.
#    * Names: at least 5 letters (not 4) + _DDMMYY, letters in the given order,
#      each letter used at least once.
#
# 5. In each folder, create a random number of files.
#    * The number must be different for each folder.
#    * File names: at least 5 letters + _DDMMYY + .extension.
#    * Each file is parameter 3 MB in size.
#
# 6. Before every folder and file, check free space on / (df -h /).
#    Stop when only 1GB is left.
#
# 7. Log every folder and file: full path, creation date, size.
#
# 8. At the end:
#    * Show start time, end time and total running time.
#    * Add the same three lines to the log file.
