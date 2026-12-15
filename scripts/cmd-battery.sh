#!/bin/bash
source $IVANTU_SCRIPTS_DIR/conio.sh

# battery=$(upower -e)
# battery_info=$(upower -i "$battery"[n])

function report_batteries ()
{
   local index=1

   printf -v s " %-36s %-9s %-9s %-15s %-32s" "Device" "Charge" "Health" "State" "Id"
   ___cr
   ___print_info_bg "$s"
   ___cr

   for dev in $(upower -e); do
      if [[ "$dev" == *battery* || "$dev" == *mouse* ]]; then
         info=$(upower -i "$dev")

         model=$(echo "$info" | sed -n 's/^[[:space:]]*model:[[:space:]]*//p' | head -1)
         percentage=$(echo "$info" | sed -n 's/^[[:space:]]*percentage:[[:space:]]*//p' | head -1)
         capacity=$(echo "$info" | sed -n 's/^[[:space:]]*capacity:[[:space:]]*//p' | head -1)
         state=$(echo "$info" | sed -n 's/^[[:space:]]*state:[[:space:]]*//p' | head -1)

         # Detectar información adicional en los porcentajes
         percentage_raw=$percentage
         capacity_raw=$capacity

         percentage=$(echo "$percentage_raw" | grep -oE '[0-9]+([.,][0-9]+)?%' | head -1)
         capacity=$(echo "$capacity_raw" | grep -oE '[0-9]+([.,][0-9]+)?%' | head -1)

         # Añadir * si existe información adicional
         if [[ -n "$percentage" && "$percentage_raw" != "$percentage" ]]; then
            percentage="${percentage}*"
         fi

         if [[ -n "$capacity" && "$capacity_raw" != "$capacity" ]]; then
            capacity="${capacity}*"
         fi

         # Valores alternativos
         model=${model:-unknown}
         percentage=${percentage:-n/a}
         capacity=${capacity:-n/a}
         state=${state:-n/a}

         printf -v s " <1>%-36.36s<0> %-9s %-9s %-15.15s %-32s" "$model" "$percentage" "$capacity" "$state" "<2>$index<0>:$(basename "$dev")"
         ___print_info "$s\n"
      fi
      let "index++"
   done
   ___cr
}

function report_battery ()
{
   local index=1
   local devid=$1

   ___cr
   for dev in $(upower -e); do
      if [[ "$index" == "$devid" ]]; then
         upower -i "$dev"
         return
      fi
      let "index++"
   done
   ___print_error "<1>Error<0>: Device id #<2>$devid<0> not found.\n"
   report_batteries
}


id="$1"
if [[ "$id" == "" ]]; then
   report_batteries
else
   report_battery "$id"
fi

