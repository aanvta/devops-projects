#!/bin/bash

check_args_count() {
    [ "$1" -eq 1 ]
}

is_number() {
    [[ "$1" =~ ^[+-]?[0-9]+([.][0-9]+)?$ ]]
}