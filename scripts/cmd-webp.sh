#!/bin/bash
source $IVANTU_SCRIPTS_DIR/conio.sh

M_CV="cv"
M_MX="mx"
FILES=()
_mode=""
# set -e

# -----------------------------------------------------------------------------
# Display script usage information.
#
# Parameters:
#   None.
#
# Returns:
#   Always returns 0.
function show_help ()
{
   local script=${0##*/}

   ___command_usage "$script" "OPTIONS FILE [FILE ...]" "Convert image files to webp format using cwebp."
   ___print $_ansi_underline"Options"$_ansi_underline_off":\n"
   cat << EOF
   -m, --mode    Conversion mode.

EOF
   ___print $_ansi_underline"Modes"$_ansi_underline_off":\n"
   cat << EOF
   cv            Lossless compression.
   mx            Lossy compression (76% quality).

EOF
   return 0
}

# -----------------------------------------------------------------------------
# Parse and validate command-line arguments.
#
# Parameters:
#   Arguments: Command-line options and search strings.
#
# Returns:
#   0 if the arguments are valid.
#   1 if an invalid option or argument is found.
function parse_arguments ()
{
   # Procesar opciones
   while [[ $# -gt 0 ]]; do
      case "$1" in
         -h|--help)
               show_help
               exit 0
               ;;
         -m|--mode)
               if [[ $# -lt 2 ]]; then
                  ___print_error "<1>Error<0>: Missing <2>mode<0>.\n"
                  return 1
               fi
               _mode="$2"
               shift 2
               ;;
         --)
               shift
               FILES+=("$@")
               break
               ;;
         -*)
               ___print_error "<1>Error<0>: Unknown option: <2>$1<0>\n"
               exit 1
               ;;
         *)
               FILES+=("$1")
               shift
               ;;
      esac
   done

   if [[ "$_mode" != "$M_CV" && "$_mode" != "$M_MX" ]]; then
      ___print_error "<1>Error<0>: mode must be <2>$M_CV<0> or <2>$M_MX<0>.\n"
      return 1
   fi

   if [[ ${#FILES[@]} -eq 0 ]]; then
      ___print_error "<1>Error<0>: At least one filename must be provided.\n"
      return 1
   fi

   return 0
}


# -----------------------------------------------------------------------------
# Convert file using mode.
#
# Parameters:
#   file: filenmae of image to convert using mode.
#
# Returns:
#   0 ok
#   1 error
function convert ()
{
   local file="$1"
   local filename="${file%.*}".webp
   local color result

   if [[ "$_mode" == "$M_MX" ]]; then
      color=$_ansi_red
   else
      color=$_ansi_green
   fi
   ___print_info_bg " $file <3>$color--><0> $filename "
   ___cr

   if [[ -f "$filename" ]]; then
      ___print_warning " File <1>$filename<0> already exists. Overwrite? (<2>y<0>/<2>N<0>): "
      read -r answer
      case "$answer" in
         y|Y|yes|YES)
                     ;;
                  *) ___print_error "Skipped.\n"
                     ___cr
                     return 0
                     ;;
      esac
   fi

   if [[ "$_mode" == "$M_MX" ]]; then
      cwebp -q 76 -m 6 -pass 10 "$file" -o "$filename"
      result=$?
   else
      cwebp -lossless -z 9 -m 6 -exact "$file" -o "$filename"
      result=$?
   fi
   ___cr

   return $?
}

# -----------------------------------------------------------------------------
# Main execution.
function main ()
{
   if ! parse_arguments "$@"; then
      printf 'Use --help for usage information.\n' >&2
      exit 1
   fi

   for index in "${!FILES[@]}"; do
      convert "${FILES[$index]}"
   done
}

main "$@"
