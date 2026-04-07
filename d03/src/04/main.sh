#!/bin/bash

source "$(dirname "$0")/defaults.sh"
source "$(dirname "$0")/validate.sh"
source "$(dirname "$0")/colors.sh"
source "$(dirname "$0")/system_info.sh"

CONFIG_FILE="$(dirname "$0")/config.conf"

if [ -f "$CONFIG_FILE" ]; then
    source "$CONFIG_FILE"
fi

bg1="${column1_background:-$DEFAULT_COLUMN1_BACKGROUND}"
fg1="${column1_font_color:-$DEFAULT_COLUMN1_FONT_COLOR}"
bg2="${column2_background:-$DEFAULT_COLUMN2_BACKGROUND}"
fg2="${column2_font_color:-$DEFAULT_COLUMN2_FONT_COLOR}"

if ! validate_colors "$bg1" "$fg1" "$bg2" "$fg2"; then
    exit 1
fi

print_colored_info "$bg1" "$fg1" "$bg2" "$fg2"

echo

print_scheme_line "Column 1 background" "${column1_background:-default}" "$bg1"
print_scheme_line "Column 1 font color" "${column1_font_color:-default}" "$fg1"
print_scheme_line "Column 2 background" "${column2_background:-default}" "$bg2"
print_scheme_line "Column 2 font color" "${column2_font_color:-default}" "$fg2"