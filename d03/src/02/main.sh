#!/bin/bash

source "$(dirname "$0")/system_info.sh"
source "$(dirname "$0")/save.sh"

info="$(get_system_info)"
echo "$info"

echo
read -r -p "Write data to file? (Y/N): " answer

if [[ "$answer" == "Y" || "$answer" == "y" ]]; then
    save_to_file "$info"
fi