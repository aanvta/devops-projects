#!/bin/bash

source "$(dirname "$0")/check.sh"

if ! check_args_count "$#"; then
    echo "Invalid input"
    exit 1
fi

param="$1"

if is_number "$param"; then
    echo "Invalid input"
    exit 1
fi

echo "$param"