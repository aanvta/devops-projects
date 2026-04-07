#!/bin/bash

get_timezone() {
    local tz
    tz=$(timedatectl show --property=Timezone --value 2>/dev/null)
    local utc_offset
    utc_offset=$(date +%:z | sed 's/\([+-][0-9][0-9]\):\([0-9][0-9]\)/UTC \1/')
    echo "$tz $utc_offset"
}

get_os() {
    . /etc/os-release
    echo "$PRETTY_NAME"
}

get_uptime_pretty() {
    uptime -p | sed 's/up //'
}

get_uptime_seconds() {
    awk '{print int($1)}' /proc/uptime
}

get_ip() {
    ip -4 addr show | awk '/inet / && $2 !~ /^127/ {print $2}' | head -n 1 | cut -d/ -f1
}

get_mask() {
    local cidr
    cidr=$(ip -4 addr show | awk '/inet / && $2 !~ /^127/ {print $2}' | head -n 1 | cut -d/ -f2)

    local full_mask=""
    local i
    local octet
    for i in 1 2 3 4; do
        if [ "$cidr" -ge 8 ]; then
            octet=255
            cidr=$((cidr - 8))
        else
            octet=$((256 - 2**(8 - cidr)))
            if [ "$cidr" -eq 0 ]; then
                octet=0
            fi
            cidr=0
        fi

        if [ -z "$full_mask" ]; then
            full_mask="$octet"
        else
            full_mask="$full_mask.$octet"
        fi
    done
    echo "$full_mask"
}

get_gateway() {
    ip route | awk '/default/ {print $3}' | head -n 1
}

get_ram_total() {
    awk '/MemTotal/ {printf "%.3f GB", $2/1024/1024}' /proc/meminfo
}

get_ram_free() {
    awk '/MemAvailable/ {printf "%.3f GB", $2/1024/1024}' /proc/meminfo
}

get_ram_used() {
    awk '
    /MemTotal/ {total=$2}
    /MemAvailable/ {avail=$2}
    END {printf "%.3f GB", (total-avail)/1024/1024}
    ' /proc/meminfo
}

get_space_root() {
    df / --output=size -BM | tail -n 1 | tr -dc '0-9' | awk '{printf "%.2f MB", $1}'
}

get_space_root_used() {
    df / --output=used -BM | tail -n 1 | tr -dc '0-9' | awk '{printf "%.2f MB", $1}'
}

get_space_root_free() {
    df / --output=avail -BM | tail -n 1 | tr -dc '0-9' | awk '{printf "%.2f MB", $1}'
}

get_system_info() {
    cat <<EOF
HOSTNAME = $(hostname)
TIMEZONE = $(get_timezone)
USER = $(whoami)
OS = $(get_os)
DATE = $(date +"%d %B %Y %H:%M:%S")
UPTIME = $(get_uptime_pretty)
UPTIME_SEC = $(get_uptime_seconds)
IP = $(get_ip)
MASK = $(get_mask)
GATEWAY = $(get_gateway)
RAM_TOTAL = $(get_ram_total)
RAM_USED = $(get_ram_used)
RAM_FREE = $(get_ram_free)
SPACE_ROOT = $(get_space_root)
SPACE_ROOT_USED = $(get_space_root_used)
SPACE_ROOT_FREE = $(get_space_root_free)
EOF
}