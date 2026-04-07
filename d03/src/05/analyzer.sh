#!/bin/bash

validate() {
    if [ $# -ne 1 ]; then
        echo "Error: need exactly one parameter"
        return 1
    fi

    local dir="$1"

    if [[ "$dir" != */ ]]; then
        echo "Error: directory path must end with '/'"
        return 1
    fi

    if [ ! -d "$dir" ]; then
        echo "Error: directory does not exist"
        return 1
    fi

    return 0
}

print_folder_stats() {
    local dir="$1"
    local total_folders

    total_folders=$(find "$dir" -type d 2>/dev/null | wc -l)
    echo "Total number of folders (including all nested ones) = $total_folders"
}

print_top_folders() {
    local dir="$1"
    local i=1

    echo "TOP 5 folders of maximum size arranged in descending order (path and size):"

    while read -r size path; do
        [ -z "$path" ] && continue
        echo "$i - $path, $(format_size "$size")"
        i=$((i + 1))
    done < <(find "$dir" -type d 2>/dev/null -exec du -sk {} + 2>/dev/null | sort -rn | head -5)
}

print_file_stats() {
    local dir="$1"
    local total_files
    local conf_files
    local text_files
    local exec_files
    local log_files
    local archive_files
    local sym_links

    total_files=$(find "$dir" -type f 2>/dev/null | wc -l)
    conf_files=$(find "$dir" -type f -name "*.conf" 2>/dev/null | wc -l)
    text_files=$(find "$dir" -type f -exec file -b --mime-type {} \; 2>/dev/null | grep -c '^text/')
    exec_files=$(find "$dir" -type f -executable 2>/dev/null | wc -l)
    log_files=$(find "$dir" -type f -name "*.log" 2>/dev/null | wc -l)
    archive_files=$(find "$dir" -type f \( -name "*.tar" -o -name "*.gz" -o -name "*.bz2" -o -name "*.zip" -o -name "*.7z" -o -name "*.rar" \) 2>/dev/null | wc -l)
    sym_links=$(find "$dir" -type l 2>/dev/null | wc -l)

    echo "Total number of files = $total_files"
    echo "Number of:"
    echo "Configuration files (with the .conf extension) = $conf_files"
    echo "Text files = $text_files"
    echo "Executable files = $exec_files"
    echo "Log files (with the extension .log) = $log_files"
    echo "Archive files = $archive_files"
    echo "Symbolic links = $sym_links"
}

print_top_files() {
    local dir="$1"
    local i=1
    local file_type

    echo "TOP 10 files of maximum size arranged in descending order (path, size and type):"

    while read -r size path; do
        [ -z "$path" ] && continue
        file_type=$(get_file_type "$path")
        echo "$i - $path, $(format_size "$size"), $file_type"
        i=$((i + 1))
    done < <(find "$dir" -type f 2>/dev/null -exec du -sk {} + 2>/dev/null | sort -rn | head -10)
}

print_top_exec() {
    local dir="$1"
    local i=1
    local md5

    echo "TOP 10 executable files of the maximum size arranged in descending order (path, size and MD5 hash of file):"

    while read -r size path; do
        [ -z "$path" ] && continue
        md5=$(md5sum "$path" 2>/dev/null | awk '{print $1}')
        echo "$i - $path, $(format_size "$size"), $md5"
        i=$((i + 1))
    done < <(find "$dir" -type f -executable 2>/dev/null -exec du -sk {} + 2>/dev/null | sort -rn | head -10)
}

run() {
    local start_time
    local end_time
    local execution_time
    local dir

    start_time=$(date +%s.%N)

    validate "$@" || exit 1
    dir="$1"

    print_folder_stats "$dir"
    print_top_folders "$dir"
    print_file_stats "$dir"
    print_top_files "$dir"
    print_top_exec "$dir"

    end_time=$(date +%s.%N)
    execution_time=$(awk -v start="$start_time" -v end="$end_time" 'BEGIN {printf "%.3f", end - start}')

    echo "Script execution time (in seconds) = $execution_time"
}