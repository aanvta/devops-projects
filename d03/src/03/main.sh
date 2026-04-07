#!/bin/bash

source "$(dirname "$0")/validate.sh"
source "$(dirname "$0")/colors.sh"
source "$(dirname "$0")/system_info.sh"

if ! validate_args_count "$#"; then
    echo "Error: 4 numeric parameters are required."
    exit 1
fi

if ! validate_colors "$1" "$2" "$3" "$4"; then
    exit 1
fi

print_colored_info "$1" "$2" "$3" "$4"