#!/bin/bash

get_bg_code() {
    case "$1" in
        1) echo 47 ;; # white
        2) echo 41 ;; # red
        3) echo 42 ;; # green
        4) echo 44 ;; # blue
        5) echo 45 ;; # purple
        6) echo 40 ;; # black
    esac
}

get_fg_code() {
    case "$1" in
        1) echo 37 ;; # white
        2) echo 31 ;; # red
        3) echo 32 ;; # green
        4) echo 34 ;; # blue
        5) echo 35 ;; # purple
        6) echo 30 ;; # black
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