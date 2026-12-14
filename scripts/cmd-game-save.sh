#!/bin/bash
source $IVANTU_SCRIPTS_DIR/conio.sh

file="backup.sh"
backup_path=""
game="$1"
comment="$2"


case $game in

   "ck"|"CK") backup_path="$HOME/Dropbox/Apps/Games/00-savegames/Active/Core Keeper"
              ___print_error "Ensure game directory: <1>$game<0>.\n"
              exit
              ;;
   "gd"|"GD") backup_path="$HOME/Dropbox/Apps/Games/00-savegames/Active/Grim Dawn"
              ;;
     "v"|"V") backup_path="$HOME/Dropbox/Apps/Games/00-savegames/Active/Valheim"
              ;;

   "d2"|"D2") backup_path="$HOME/Dropbox/Apps/Games/00-savegames/Active/Diablo II Resurrected"
              ;;

          "") ___command_usage "gsave" "gameid [\"comment\"]" "Backup selected game samegames."
              ___print $_ansi_underline"gameid's"$_ansi_underline_off":\n"

cat << EOF
   ck - Core Keeper
   d2 - Diablo II Resurrected
   gd - Grim Dawn
   v  - Valheim

EOF
              exit
              ;;

           *) ___print_error "Unknown game <1>$game<0>.\n"
              exit
              ;;
esac


pushd . >/dev/null

cd "$backup_path"

if test -f "$file"; then
   bash "$file" "$comment"
else
   ___print_error "File <1>$file<0> not found in directory <2>$backup_path<0>.\n"
fi

popd >/dev/null
