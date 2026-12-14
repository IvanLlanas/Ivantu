#!/bin/bash
source $IVANTU_SCRIPTS_DIR/conio.sh

# ----------------------------------------------------------------------
# cmd-find-text.sh 1.0 (2026/12/14)
# ----------------------------------------------------------------------

# -----------------------------------------------------------------------------
# Global variables
MAX_FILE_SIZE=1000000
SEARCH_DIR="."
FILE_MASK="*"
VERBOSE=0
CASE_INSENSITIVE=false
ABSOLUTE_PATHS=false
SHOW_CONFIG=false
SHOW_LINE_NUMBERS=false
FOLLOW_LINKS=false
SEARCH_STRINGS=()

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

   ___command_usage "$script" "[OPTIONS] STRING [STRING ...]" "Search for literal string(s) in files recursively."
   ___print $_ansi_underline"Options"$_ansi_underline_off":\n"
   cat << EOF
   -z, --maxsize BYTES       Maximum file size (default: 1000000)
   -d, --directory DIR       Starting directory (default: .)
   -f, --files MASK          File name mask (default: *)
   -v, --verbose LEVEL       Progress level: 0, 1 or 2 (default: 0)
   -i, --case-insensitive    Ignore case differences
   -n, --line-numbers        Display line numbers for each occurrence
   -p, --absolute-paths      Display absolute file paths
   -L, --follow-links        Follow symbolic links
   -c, --show-config         Display the current configuration before searching
   -h, --help                Display this help message

EOF
   ___print $_ansi_underline"Examples"$_ansi_underline_off":\n"
   cat << EOF
   $script "hello" "world"
   $script -z 500000 -f "*.txt" "hello"
   $script -d /var/log -v 2 -i -- "error" "warning"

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
   local option_value

   while [[ $# -gt 0 ]]; do
      case "$1" in
         -h|--help)
            show_help
            exit 0
            ;;

         -z|--maxsize)
            if [[ $# -lt 2 ]]; then
               # printf 'Error: Missing value for %s\n' "$1" >&2
               ___print_error "<1>Error<0>: Missing value for <2>$1<0>\n"
               return 1
            fi
            MAX_FILE_SIZE="$2"
            shift 2
            ;;

         -d|--directory)
            if [[ $# -lt 2 ]]; then
               # printf 'Error: Missing value for %s\n' "$1" >&2
               ___print_error "<1>Error<0>: Missing value for <2>$1<0>\n"
               return 1
            fi
            SEARCH_DIR="$2"
            shift 2
            ;;

         -f|--files)
            if [[ $# -lt 2 ]]; then
               # printf 'Error: Missing value for %s\n' "$1" >&2
               ___print_error "<1>Error<0>: Missing value for <2>$1<0>\n"
               return 1
            fi
            FILE_MASK="$2"
            shift 2
            ;;

         -v|--verbose)
            if [[ $# -lt 2 ]]; then
               # printf 'Error: Missing value for %s\n' "$1" >&2
               ___print_error "<1>Error<0>: Missing value for <2>$1<0>\n"
               return 1
            fi
            VERBOSE="$2"
            shift 2
            ;;

         -L|--follow-links)
            FOLLOW_LINKS=true
            shift
            ;;

         -i|--case-insensitive)
            CASE_INSENSITIVE=true
            shift
            ;;

         -p|--absolute-paths)
            ABSOLUTE_PATHS=true
            shift
            ;;

         -n|--line-numbers)
            SHOW_LINE_NUMBERS=true
            shift
            ;;

         -c|--show-config)
            SHOW_CONFIG=true
            shift
            ;;

         --)
            shift
            SEARCH_STRINGS+=("$@")
            break
            ;;

         -*)
            # printf 'Error: Unknown option: %s\n' "$1" >&2
            ___print_error "<1>Error<0>: Unknown option: <2>$1<0>\n"
            return 1
            ;;

         *)
            SEARCH_STRINGS+=("$1")
            shift
            ;;
      esac
   done

   # Validate maximum file size.
   if [[ ! "$MAX_FILE_SIZE" =~ ^[0-9]+$ ]]; then
      # printf 'Error: Maximum file size must be a non-negative integer.\n' >&2
      ___print_error "<1>Error<0>: Maximum file size must be a non-negative integer.\n"
      return 1
   fi

   # Validate verbosity level.
   if [[ ! "$VERBOSE" =~ ^[0-2]$ ]]; then
      # printf 'Error: Verbosity level must be 0, 1 or 2.\n' >&2
      ___print_error "<1>Error<0>: Verbosity level must be 0, 1 or 2.\n"
      return 1
   fi

   # Validate search strings.
   if [[ ${#SEARCH_STRINGS[@]} -eq 0 ]]; then
      # printf 'Error: At least one search string must be provided.\n' >&2
      ___print_error "<1>Error<0>: At least one search string must be provided.\n"
      return 1
   fi

   return 0
}


# -----------------------------------------------------------------------------
# Force Bash to update the terminal dimensions.
#
# Parameters:
#    None.
#
# Returns:
#    Updates the COLUMNS variable.
function update_screen_columns ()
{
   local current_columns="$COLUMNS"
   sleep 0
   return 0
}

# -----------------------------------------------------------------------------
# Escape special characters in a file path for display.
#
# Parameters:
#    $1: File or directory path.
#
# Returns:
#    Prints the escaped path to standard output.
function escape_path ()
{
   local path

   path="$1"

   printf '%q' "$path"

   return 0
}

# -----------------------------------------------------------------------------
# Convert a path to an absolute path without resolving symbolic links.
#
# Parameters:
#    $1: File or directory path.
#
# Returns:
#    Prints the absolute path to standard output.
function make_absolute_path ()
{
   local path
   local absolute_path

   path="$1"

   if [[ "$path" == /* ]]; then
      absolute_path="$path"
   else
      #absolute_path="$PWD/$path"
      absolute_path="$PWD/${path#./}"
   fi

   printf '%s\n' "$absolute_path"

   return 0
}

# -----------------------------------------------------------------------------
# Find files matching the configured directory, name mask and size limit.
#
# Parameters:
#   None.
#
# Returns:
#   0 if the directory traversal completes successfully.
#   1 if the directory traversal fails.
function find_files ()
{
   local entry
   local find_status
   local -a find_options

   find_options=()

   if [[ "$FOLLOW_LINKS" == true ]]; then
      find_options=(-L)
   fi

   find "${find_options[@]}" "$SEARCH_DIR" \
      \( -type d -o \
         \( -type f \
            -name "$FILE_MASK" \
            -size "-$((MAX_FILE_SIZE + 1))c" \
         \) \
      \) -print0 \
      2> >(if [[ "$VERBOSE" -eq 0 ]]; then
         grep -v 'Permission denied' >&2
      else
         cat >&2
      fi) |
   while IFS= read -r -d '' entry; do
      if [[ -d "$entry" ]]; then
         if [[ "$VERBOSE" -ge 1 ]]; then
            show_progress "$entry" "directory"
         fi
      else
         if [[ "$VERBOSE" -ge 2 ]]; then
            show_progress "$entry" "file"
         fi

         search_file "$entry"
      fi
   done

   find_status=${PIPESTATUS[0]}

   clear_progress

   if [[ "$find_status" -ne 0 ]]; then
      # printf 'Error: Directory traversal failed.\n' >&2
      ___printf_error "<1>Error<0>: Directory traversal failed.\n"
      return 1
   fi

   return 0
}

# -----------------------------------------------------------------------------
# Display the current search location on a single terminal line.
#
# Parameters:
#   $1: Current path.
#   $2: Entry type (directory or file).
#
# Returns:
#   0 on success.
function show_progress ()
{
   if [[ ! -t 1 ]]; then
      return 0
   fi

   local entry
   local entry_type
   local directory_name
   local file_name
   local terminal_width
   local message
   local max_length
   local display_directory
   local display_file

   entry="$1"
   entry_type="$2"
#  terminal_width="${COLUMNS:-$(tput cols 2>/dev/null)}"
   terminal_width="$COLUMNS"

   if [[ -z "$terminal_width" ]]; then
      terminal_width=80
   fi

   if [[ "$VERBOSE" -eq 1 ]]; then
      message="Searching: $(escape_path "$entry")"
   else
      if [[ "$entry_type" == "directory" ]]; then
         if [[ "$ABSOLUTE_PATHS" == true ]]; then
            message="Searching: $(escape_path "$(make_absolute_path "$entry")")"
         else
            message="Searching: $(escape_path "$entry")"
         fi
      else
         directory_name="${entry%/*}"
         file_name="${entry##*/}"

         if [[ "$directory_name" == "$entry" ]]; then
            directory_name="."
         fi

         if [[ "$ABSOLUTE_PATHS" == true ]]; then
            display_directory=$(escape_path "$(make_absolute_path "$directory_name")")
         else
            display_directory=$(escape_path "$directory_name")
         fi
         display_file=$(escape_path "$file_name")

         message="Searching: $display_directory/ $display_file"
      fi
   fi

   max_length=$((terminal_width - 1))

   if [[ ${#message} -gt $max_length ]]; then
      message="${message:0:$((max_length - 3))}..."
   fi

   printf '\r\033[K%s' "$message"

   return 0
}

# -----------------------------------------------------------------------------
# Clear the current progress line.
#
# Parameters:
#   None.
#
# Returns:
#   0 on success.
function clear_progress ()
{
   if [[ -t 1 ]] && [[ "$VERBOSE" -gt 0 ]]; then
      printf '\r\033[K'
   fi
   return 0
}

# -----------------------------------------------------------------------------
# Search a file for every configured search string.
# Parameters:
#    $1: Path of the file to search.
# Returns:
#    0 if at least one match is found.
#    1 if no matches are found.
#    2 if the file cannot be read.
function search_file ()
{
   local file
   local line
   local haystack
   local needle
   local prefix
   local count
   local index
   local found
   local file_descriptor
   local read_status
   local -a occurrence_counts
   local display_file display_dir display_name
   local match
   local -a grep_options

   file="$1"
   found=false
   occurrence_counts=()

   if [[ ! -r "$file" ]]; then
      # printf 'Error: Cannot read file: %s\n' "$file" >&2
      ___print_error "<1>Error<0>: Cannot read file: <1>$file<0>\n"
      return 2
   fi

   for index in "${!SEARCH_STRINGS[@]}"; do
      count=0
      needle="${SEARCH_STRINGS[$index]}"

      if [[ "$CASE_INSENSITIVE" == true ]]; then
         needle="${needle,,}"
      fi

      if [[ -z "$needle" ]]; then
         # printf 'Error: Empty search strings are not supported.\n' >&2
         ___print_error "<1>Error<0>: Empty search strings are not supported.\n"
         return 2
      fi

      if ! exec {file_descriptor}< "$file"; then
         # printf 'Error: Cannot open file: %s\n' "$file" >&2
         ___print_error "<1>Error<0>: Cannot open file: <1>$file<0>\n"
         return 2
      fi

      while true; do
         line=""

         IFS= read -r line <&"$file_descriptor"
         read_status=$?

         if [[ "$read_status" -ne 0 ]] && [[ -z "$line" ]]; then
            break
         fi

         if [[ "$CASE_INSENSITIVE" == true ]]; then
            haystack="${line,,}"
         else
            haystack="$line"
         fi

         while [[ "$haystack" == *"$needle"* ]]; do
            prefix="${haystack%%"$needle"*}"
            count=$((count + 1))
            haystack="${haystack:$(( ${#prefix} + 1 ))}"
         done

         if [[ "$read_status" -ne 0 ]]; then
            break
         fi
      done

      exec {file_descriptor}<&-

      occurrence_counts+=("$count")

      if [[ "$count" -gt 0 ]]; then
         found=true
      fi
   done

   if [[ "$found" == false ]]; then
      return 1
   fi

   if [[ "$VERBOSE" -gt 0 ]] && [[ -t 1 ]]; then
      printf '\r\033[K'
   fi

   if [[ "$ABSOLUTE_PATHS" == true ]]; then
      display_file=$(escape_path "$(make_absolute_path "$file")")
   else
      display_file=$(escape_path "$file")
   fi
   # printf '%s\n' "$display_file"
   # ___print_info "$display_file\n
   display_dir=$(dirname "$display_file")
   display_name=$(basename "$display_file")
   ___print_info "$display_dir/<1>$display_name<0>\n"

   for index in "${!SEARCH_STRINGS[@]}"; do
      count="${occurrence_counts[$index]}"

      if [[ "$count" -gt 0 ]]; then
         # printf '   %s: %d occurrences\n' "${SEARCH_STRINGS[$index]}" "$count"
         ___print_info "   <2>${SEARCH_STRINGS[$index]}<0>"
         printf ': %d occurrences\n' "$count"

         if [[ "$SHOW_LINE_NUMBERS" == true ]]; then
            grep_options=(-nF)

            if [[ "$CASE_INSENSITIVE" == true ]]; then
               grep_options+=(-i)
            fi

            while IFS= read -r match; do
               printf '   %s\n' "$match"
            done < <(grep "${grep_options[@]}" -- "${SEARCH_STRINGS[$index]}" "$file")
         fi
      fi
   done

   ___cr

   return 0
}

# -----------------------------------------------------------------------------
# Search a file for every configured search string.
# Parameters:
#    $1: Path of the file to search.
# Returns:
#    0 if at least one match is found.
#    1 if no matches are found.
#    2 if the file cannot be read.
function bool_color ()
{
   if [[ "$1" == true ]]; then
      ___print "$_ansi_lgreen"
   else
      ___print "$_ansi_lblack"
   fi
}

# -----------------------------------------------------------------------------
# Main execution.
function main ()
{
   local search_string

   if ! parse_arguments "$@"; then
      printf 'Use --help for usage information.\n' >&2
      exit 1
   fi

   if [[ "$SHOW_CONFIG" == true ]]; then
      local first=true
      ___print $_ansi_underline"Configuration"$_ansi_underline_off":\n"
      ___print '        Maximum size: '
            ___print_info "<2>$MAX_FILE_SIZE bytes<0>\n"
      ___print '           Directory: '
            ___print_info "<2>$SEARCH_DIR<0>\n"
      ___print '           File mask: '
            ___print_info "<2>$FILE_MASK<0>\n"
      ___print '             Verbose: '
            ___print_info "<2>$VERBOSE<0>\n"
      ___print '    Case insensitive: '
            bool_color $CASE_INSENSITIVE
            ___print "$CASE_INSENSITIVE$_ansi_off\n"
      ___print '      Absolute paths: '
            bool_color $ABSOLUTE_PATHS
            ___print "$ABSOLUTE_PATHS$_ansi_off\n"
      ___print '   Show line numbers: '
            bool_color $SHOW_LINE_NUMBERS
            ___print "$SHOW_LINE_NUMBERS$_ansi_off\n"
      ___print '        Follow links: '
            bool_color $FOLLOW_LINKS
            ___print "$FOLLOW_LINKS$_ansi_off\n"
      for search_string in "${SEARCH_STRINGS[@]}"; do
         if [[ "$first" == true ]]; then
            printf '      Search strings: '
            ___print_info "<2>$search_string<0>\n"
         else
            ___print_info "                      <2>$search_string<0>\n"
         fi
         first=false
      done
      ___cr
   fi

   if [[ ! -d "$SEARCH_DIR" ]]; then
      # printf 'Error: Directory does not exist: %s\n' "$SEARCH_DIR" >&2
      ___print_error "<1>Error<0>: Directory does not exist: <2>$SEARCH_DIR<0>\n"
      exit 1
   fi

   update_screen_columns
   if ! find_files; then
      exit 1
   fi
}

main "$@"
