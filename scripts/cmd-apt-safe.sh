#!/bin/bash

function show_help ()
{
   local script=${0##*/}

   cat << EOF
$script = "sudo apt -s"
Usage: $script [OPTIONS] STRING [STRING ...]
EOF
   apt
   return 0
}


if [[ $# -le 0 ]]; then
   show_help
   exit 0
fi


CRITICAL='^(ubuntu-desktop.*|ubuntu-session.*|gdm3|gnome-.*|mutter.*|xwayland)$'

# Obtener la simulación de APT
output=$(apt -s "$@" 2>&1)
status=$?

echo "$output"

[ $status -ne 0 ] && exit $status

# Obtener paquetes que APT pretende eliminar:
#   Remv paquete ...
#   Purg paquete ...
removed=$(printf '%s\n' "$output" |
    sed -n 's/^\(Remv\|Purg\) \([^ :[]*\).*/\2/p')

dangerous=$(printf '%s\n' "$removed" |
    grep -E "$CRITICAL" || true)

if [ -n "$dangerous" ]; then
    echo
    echo "============================================================"
    echo "  ¡¡¡ ATENCIÓN: SE VA A ELIMINAR PARTE DEL ESCRITORIO !!!"
    echo "============================================================"
    echo
    echo "$dangerous"
    echo
    echo "Operación ABORTADA."
    exit 42
fi

exec sudo apt "$@"
