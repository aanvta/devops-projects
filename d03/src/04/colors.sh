#!/bin/bash

get_bg_code() {
    case "$1" in
        1) echo 47 ;;
        2) echo 41 ;;
        3) echo 42 ;;
        4) echo 44 ;;
        5) echo 45 ;;
        6) echo 40 ;;
    esac
}

get_fg_code() {
    case "$1" in
        1) echo 37 ;;
        2) echo 31 ;;
        3) echo 32 ;;
        4) echo 34 ;;
        5) echo 35 ;;
        6) echo 30 ;;
    esac
}

get_color_name() {
    case "$1" in
        1) echo "white" ;;
        2) echo "red" ;;
        3) echo "green" ;;
        4) echo "blue" ;;
        5) echo "purple" ;;
        6) echo "black" ;;
    esac
}

print_line() {
    local name="$1"
    local value="$2"
    local bg1="$3"
    local fg1="$4"
    local bg2="$5"
    local fg2="$6"

    printf "\e[%s;%sm%s\e[0m = \e[%s;%sm%s\e[0m\n" \
        "$(get_bg_code "$bg1")" "$(get_fg_code "$fg1")" "$name" \
        "$(get_bg_code "$bg2")" "$(get_fg_code "$fg2")" "$value"
}

print_colored_info() {
    local bg1="$1"
    local fg1="$2"
    local bg2="$3"
    local fg2="$4"

    while IFS='=' read -r key value; do
        key=$(echo "$key" | xargs)
        value=$(echo "$value" | sed 's/^ //')
        print_line "$key" "$value" "$bg1" "$fg1" "$bg2" "$fg2"
    done < <(get_system_info)
}

print_scheme_line() {
    local title="$1"
    local raw_value="$2"
    local actual_value="$3"

    if [ "$raw_value" = "default" ]; then
        echo "$title = default ($(get_color_name "$actual_value"))"
    else
        echo "$title = $raw_value ($(get_color_name "$actual_value"))"
    fi
}