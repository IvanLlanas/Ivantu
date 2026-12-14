#!/bin/bash

source "../../scripts/conio.sh"

if [[ $# -ne 1 ]]; then
   ___command_usage "$0" "config-file.dconf" "Load $extension configuration."
   exit 1
fi

if [[ ! -f "$1" ]]; then
   ___print_error_bg " File <1>$1<0> not found. "
   ___cr
   exit 1
fi

line1=$(head -n 1 -- "$1")

if [[ "$line1" == "[/]" ]]; then
   dconf load "$path" < "$1"
else
   ___print_error_bg " Invalid dconf file. "
   ___cr
   exit 1
fi
