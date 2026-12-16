#!/bin/bash
source $IVANTU_SCRIPTS_DIR/conio.sh

# battery=$(upower -e)
# battery_info=$(upower -i "$battery"[n])

_na="n/a"

_device_types=(
   "Unknown"           # 0
   "Line Power"        "Battery"           "UPS"               "Monitor"           "Mouse"             # 5
   "Keyboard"          "PDA"               "Phone"             "Media Player"      "Tablet"            # 10
   "Computer"          "Gaming Input"      "Pen"               "Touchpad"          "Modem"             # 15
   "Network"           "Headset"           "Speakers"          "Headphones"        "Video"             # 20
   "Other Audio"       "Remote Control"    "Printer"           "Scanner"           "Camera"            # 25
   "Wearable"          "Toy"               "Bluetooth Generic" # 28
)

_states=(
   "Unknown"                # 0
   "Charging"               # 1
   "Discharging"            # 2
   "Empty"                  # 3
   "Fully charged"          # 4
   "Pending charge"         # 5
   "Pending discharge"      # 6
)

virtual_device=$(busctl call org.freedesktop.UPower /org/freedesktop/UPower org.freedesktop.UPower GetDisplayDevice \
                 | sed -E 's/^o "?([^"]+)"?$/\1/')

_disabled_color="$_ansi_x_dgray"

function report_batteries ()
{
   local index=1
   local dev present type model percentage capacity state cpercentage ccapacity cstate

   printf -v s " %-36s %9s %9s %-15s %-32s" "Device" "Charge" "Health" "State" "Id"
   ___cr
   ___print_info_bg "$s"
   ___cr

   for dev in $(upower -e); do
      # Don't show the virtual device.
      if [[ "$dev" != "$virtual_device" ]]; then
         present=$(busctl get-property org.freedesktop.UPower "$dev" org.freedesktop.UPower.Device IsPresent)
         present=${present#* }
         if [[ "true" ]]; then
#        if [[ "$present" == "true" ]]; then
            type=$(busctl get-property org.freedesktop.UPower "$dev" org.freedesktop.UPower.Device Type)
            type=${type#* }
            model=$(busctl get-property org.freedesktop.UPower "$dev" org.freedesktop.UPower.Device Model)
            model=${model#* }
            model=${model#\"}
            model=${model%\"}
            percentage=$(busctl get-property org.freedesktop.UPower "$dev" org.freedesktop.UPower.Device Percentage)
            percentage=${percentage#* }
            capacity=$(busctl get-property org.freedesktop.UPower "$dev" org.freedesktop.UPower.Device Capacity)
            capacity=${capacity#* }
            state=$(busctl get-property org.freedesktop.UPower "$dev" org.freedesktop.UPower.Device State)
            state=${state#* }
            # energy=$(busctl get-property org.freedesktop.UPower "$dev" org.freedesktop.UPower.Device Energy)
            # energy=${energy#* }
            # energy_full=$(busctl get-property org.freedesktop.UPower "$dev" org.freedesktop.UPower.Device EnergyFull)
            # energy_full=${energy_full#* }
            # voltage=$(busctl get-property org.freedesktop.UPower "$dev" org.freedesktop.UPower.Device Voltage)
            # voltage=${voltage#* }
            # batterylevel=$(busctl get-property org.freedesktop.UPower "$dev" org.freedesktop.UPower.Device BatteryLevel)
            # batterylevel=${batterylevel#* }
#echo "present=$present"
#echo "model=$model"
#echo "type=$type"
#echo "description=${device_types[$type]:-Unknown}"
#echo "icon=${device_icons[$type]:-X}"
#echo "percentage=$percentage"
#echo "capacity=$capacity"
#echo "state=$state"
#!echo "energy=$energy"
#!echo "energy_full=$energy_full"
#!echo "voltage=$voltage"
#!echo "batterylevel=$batterylevel"
                  if [[ "$model" == "" ]]; then
                     model="${_device_types[$type]:-Unknown}"
                  fi

                  ccapacity=""
                  cpercentage=""
                  if [[ "$capacity" != "0" ]]; then
                     percentage="$percentage%"
                     capacity="$capacity%"
                  else
                     capacity=$_na
                     ccapacity="$_disabled_color"
                     if [[ "$percentage" -gt 0 ]]; then
                        percentage="$percentage%"
                     else
                        cpercentage="$_disabled_color"
                        percentage=$_na
                     fi
                  fi

                  cstate=""
                  case "$state" in
                     1|4|5|6) cstate=$_ansi_lgreen ;;
                           2) cstate=$_ansi_lyellow ;;
                           3) cstate=$_ansi_lred ;;
                           *) cstate=$_disabled_color ;;
                  esac
                  state="${_states[$state]:-Unknown}"

                  printf -v s " <1>%-36.36s<0> %s%9s %s%9s %s%-15.15s <2>%d<0>:%-30s" \
                              "$model" \
                              "$cpercentage" "$percentage" \
                              "$ccapacity" "$capacity" \
                              "$cstate" "$state" \
                              "$index" "$(basename "$dev")"
                  ___print_info "$s\n"
         fi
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
exit




# device_icons=(
#    "❓"                     # 0
#    "🔌"                     # 1
#    "🔋"                     # 2
#    "⚡"                     # 3
#    "🖥️"                     # 4
#    "🖱️"                     # 5
#    "⌨️"                     # 6
#    "📟"                     # 7
#    "📱"                     # 8
#    "🎵"                     # 9
#    "📲"                     # 10
#    "💻"                     # 11
#    "🎮"                     # 12
#    "🖊️"                     # 13
#    "▫️"                     # 14
#    "📡"                     # 15
#    "🌐"                     # 16
#    "🎧"                     # 17
#    "🔊"                     # 18
#    "🎧"                     # 19
#    "🎥"                     # 20
#    "🎶"                     # 21
#    "🎛️"                     # 22
#    "🖨️"                     # 23
#    "📠"                     # 24
#    "📷"                     # 25
#    "⌚"                     # 26
#    "🧸"                     # 27
#    "ᛒ"                      # 28
# )
# device_icons_bw=(
#    "?"                      # 0
#    "⌁"                      # 1
#    "▣"                      # 2
#    "ϟ"                      # 3
#    "▤"                      # 4
#    "🖱"                      # 5
#    "🖮"                      # 6
#    "▯"                      # 7
#    "🖁"                      # 8
#    "♫"                      # 9
#    "▯"                      # 10
#    "⌘"                      # 11
#    "✣"                      # 12
#    "✎"                      # 13
#    "▧"                      # 14
#    "▥"                      # 15
#    "⌘"                      # 16
#    "♧"                      # 17
#    "◖"                      # 18
#    "♬"                      # 19
#    "▶"                      # 20
#    "♪"                      # 21
#    "☷"                      # 22
#    "▤"                      # 23
#    "▦"                      # 24
#    "◎"                      # 25
#    "◷"                      # 26
#    "♙"                      # 27
#    "ᛒ"                      # 28
# )
# battery_levels=(
#    "Unknown"                # 0
#    "None"                   # 1 (sin nivel de batería aproximado)
#    "Low"                    # 3
#    "Critical"               # 4
#    "Normal"                 # 5 (reservado/no utilizado habitualmente)
#    "Normal"                 # 6
#    "High"                   # 7
#    "Full"                   # 8
# )
