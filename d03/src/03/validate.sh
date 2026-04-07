#!/bin/bash

validate_args_count() {
    [ "$1" -eq 4 ]
}

is_valid_color() {
    [[ "$1" =~ ^[1-6]$ ]]
}

validate_colors() {
    local bg1="$1"
    local fg1="$2"
    local bg2="$3"
    local fg2="$4"

    if ! is_valid_color "$bg1" || ! is_valid_color "$fg1" || ! is_valid_color "$bg2" || ! is_valid_color "$fg2"; then
        echo "Error: parameters must be numbers from 1 to 6."
        echo "Please run the script again."
        return 1
    fi

    if [ "$bg1" -eq "$fg1" ] || [ "$bg2" -eq "$fg2" ]; then
        echo "Error: font and background colors of one column must not match."
        echo "Please run the script again."
        return 1
    fi

    return 0
}