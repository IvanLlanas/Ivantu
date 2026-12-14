#!/bin/bash

source "../../scripts/conio.sh"

if [[ $# -ne 1 ]]; then
   ___command_usage "$0" "config-file.dconf" "Save $extension configuration."
   exit 1
fi

if [[ -f "$1" ]]; then
   ___print_warning "File <1>$1<0> already exists.\n"
   ___print_info " Overwrite? (<2>y<0>/<2>N<0>): "
   read -r answer

   case "$answer" in
       y|Y|yes|YES)
                    ;;
                 *) ___print_error "Cancelled.\n"
                    exit 1
                    ;;
   esac
fi

dconf dump "$path" > "$1"
___print_info "Saved.\n"
exit 0
