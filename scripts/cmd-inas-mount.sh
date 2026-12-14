#!/bin/bash
source "$IVANTU_SCRIPTS_DIR/conio.sh"

_inas="192.168.1.101"
_vol1="videoteca"
_vol2="filter"

function ___samba_mount ()
{
   echo
   ___print_info_bg " Mounting <1>SAMBA<0> volumes... "
   ___cr
   ___print_info    "$_indent1$_vol1...\n"
   sudo mount -t cifs -o user,uid=1000,gid=1000,credentials=/root/.cifs  //$_inas/$_vol1/  /home/ivan/Media/$_vol1
   ___print_info    "$_indent1$_vol2...\n"
   sudo mount -t cifs -o user,uid=1000,gid=1000,credentials=/root/.cifs  //$_inas/$_vol2/  /home/ivan/Media/$_vol2
   echo
}

function ___nfs_mount ()
{
   echo
   ___print_info_bg " Mounting <1>NFS<0> volumes... "
   ___cr
   ___print_info "$_indent1$_vol1...\n"
   sudo mount -t nfs $_inas:/shared/$_vol1  /home/ivan/Media/$_vol1
   ___print_info "$_indent1$_vol2...\n"
   sudo mount -t nfs $_inas:/shared/$_vol2  /home/ivan/Media/$_vol2
   echo
}

function ___umount ()
{
   echo
   ___print_info_bg " <1>Unmounting<0> volumes and <2>shutting down<0>...... "
   ___cr
   ___print_info "$_indent1$_vol1...\n"
   sudo umount /home/ivan/Media/$_vol1
   ___print_info "$_indent1$_vol2...\n"
   sudo umount /home/ivan/Media/$_vol2
   ___print_warning_bg " <1>Shutting down<0>... "
   ___cr
   echo -ne $_ansi_lred
   ssh poweroff@$_inas
   echo -e $_ansi_off
}


function main ()
{
   local answer
   local indent="   "

   ___print_info "Connecting..."
   if ping -c 1 $_inas &> /dev/null
   then
      ___cr
   else
      ___cr
      ___print_error "INAS (<1>$_inas<0>) not reachable.\n"
      ___cr
      exit 1
   fi
   ___cr
   ___print_info "$_indent1""INAS: <1>$_inas<0> (<2>$_vol1<0>, <2>$_vol2<0>)\n"
   ___cr
   ___print_info "$_indent2""<2>1<0>. - Mount <1>NFS<0> volumes\n"
   ___print_info "$_indent2""<2>2<0>. - Mount <1>SAMBA<0> volumes\n"
   ___print_info "$_indent2""<2>3<0>. - <1>Unmount<0> volumes and <1>shutdown<0> server\n"
   ___cr
   ___print "$_indent1""? "
   read answer
   case $answer in
      '1') ___nfs_mount;;
      '2') ___samba_mount;;
      '3') ___umount;;
        *) ___print_error "Cancelled.\n"
           echo
           exit 1;;
   esac
}

main
