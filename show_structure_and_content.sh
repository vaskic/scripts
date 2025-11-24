#!/bin/bash
# =============================================
# 
# Info: 
#   1) Print schematic tree of directory
#   2) Print contents of each file with full path
#   3) Optional: filter files by extensions
# ToDo:
#   1) Add switch to choose print only tree of directory
#
# =============================================

# Colors (ANSI escape sequences)
COLOR_DIR="\033[1;34m"    # Blue for directories
COLOR_FILE="\033[0;32m"   # Green for files
COLOR_RESET="\033[0m"     # Reset

# Show help
show_help() {
    echo "Usage: $0 <directory> [extensions...]"
    echo
    echo "Description:"
    echo "  Prints a schematic tree of the specified directory"
    echo "  and displays the content of each file (full path)."
    echo
    echo "Parameters:"
    echo "  directory     Directory path to scan (required)."
    echo "  extensions    Optional list of file extensions to filter (e.g., yml yaml cfg)."
    echo "                If none provided, all files are displayed."
    echo
    echo "Examples:"
    echo "  $0 home-infrastructure                  # show all files in the project"
    echo "  $0 home-infrastructure yml yaml         # show only .yml and .yaml files"
    echo
    exit 0
}

# Check if no arguments provided
if [ $# -eq 0 ]; then
    show_help
fi

# First parameter = root directory - where to start searching
# and the rest put into the array FILTER_EXT
ROOT_DIR="$1"
shift  # remove first parameter to be able to iterate along the rest of parameters
FILTER_EXT=("$@")

# Function matches_filter to check if file matches filter
matches_filter() {
    local filename="$1"  # filename is local variable only for this function...
    if [ ${#FILTER_EXT[@]} -eq 0 ]; then
        return 0  # no filter, everything matches :)
    fi
    for ext in "${FILTER_EXT[@]}"; do
        [[ "$filename" == *.$ext ]] && return 0
    done
    return 1  # if nothing matched return false
}

# Function to print tree-like structure
print_tree() {
    local dir="$1"
    local prefix="$2"
    local entries=("$dir"/*)  # expand all subfolders in dir to array of entries
    local count=${#entries[@]}
    local i=0

    for entry in "${entries[@]}"; do
        i=$((i+1))
        local base=$(basename "$entry")
        local connector="├─"
        [ $i -eq $count ] && connector="└─"

        if [ -d "$entry" ]; then
            echo -e "${prefix}${COLOR_DIR}${connector} $base/${COLOR_RESET}"
            print_tree "$entry" "$prefix│  "
        elif [ -f "$entry" ]; then
            if matches_filter "$base"; then
                echo -e "${prefix}${COLOR_FILE}${connector} $base${COLOR_RESET}"
            fi
        fi
    done
}

# Function to print file content with full path in green
print_files() {
    local dir="$1"
    for entry in "$dir"/*; do
        if [ -d "$entry" ]; then
            print_files "$entry"
        elif [ -f "$entry" ]; then
            local base=$(basename "$entry")
            if matches_filter "$base"; then
                echo -e "=============================="
                echo -e "${COLOR_FILE}File: $entry${COLOR_RESET}"
                echo -e "${COLOR_FILE}------------------------------${COLOR_RESET}"
                cat "$entry"
                echo
            fi
        fi
    done
}


##################
#### RUN #########
##################

# Print schematic structure
echo -e "${COLOR_DIR}Project structure of $ROOT_DIR:${COLOR_RESET}"
echo -e "${COLOR_DIR}$ROOT_DIR/${COLOR_RESET}"
print_tree "$ROOT_DIR" ""

echo
echo -e "=============================="
echo -e "==== Contents of files: ======"
echo -e "=============================="

# Print contents of each file
print_files "$ROOT_DIR"


