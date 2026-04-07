#!/bin/bash

save_to_file() {
    local data="$1"
    local filename
    filename="$(date +"%d_%m_%y_%H_%M_%S").status"
    echo "$data" > "$filename"
    echo "Data saved to $filename"
}