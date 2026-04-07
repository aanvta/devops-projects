#!/bin/bash

format_size() {
    local size_kb=$1

    if [ "$size_kb" -ge 1048576 ]; then
        awk -v s="$size_kb" 'BEGIN {printf "%.2f GB", s/1024/1024}'
    elif [ "$size_kb" -ge 1024 ]; then
        awk -v s="$size_kb" 'BEGIN {printf "%.2f MB", s/1024}'
    else
        echo "${size_kb} KB"
    fi
}

get_file_type() {
    local file="$1"
    local mime

    if [[ "$file" == *.conf ]]; then
        echo "conf"
    elif [[ "$file" == *.log ]]; then
        echo "log"
    elif [[ "$file" == *.tar || "$file" == *.gz || "$file" == *.bz2 || "$file" == *.zip || "$file" == *.7z || "$file" == *.rar ]]; then
        echo "archive"
    elif [[ "$file" == *.journal || "$file" == *.journal~ ]]; then
        echo "journal"
    elif [[ -x "$file" ]]; then
        echo "executable"
    else
        mime=$(file -b --mime-type "$file" 2>/dev/null)
        if [[ "$mime" == text/* ]]; then
            echo "text"
        else
            echo "unknown"
        fi
    fi
}