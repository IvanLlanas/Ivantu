#!/bin/bash

# Functions --------------------------------------------------------------------
# function setup_terminal_profiles ()
# function setup_eza ()
# function setup_ptyxis ()
# function setup_nautilus ()
# function setup_conky ()
# function setup_bline ()
# function setup_gse_gdm_extension ()
# ------------------------------------------------------------------------------

# ------------------------------------------------------------------------------
# function setup_eza ()
# Installs eza and/or a theme file.
# ------------------------------------------------------------------------------
function setup_eza ()
{
   local eza_dir="$_applications_dir/eza"

   print_title "$var_current_category" "Install <1>eza<0> theme"
   check_and_install_optional_package "eza" "eza" 1

   if [ $var_installed -gt 0 ]; then
      if [ $var_installed -gt 1 ]; then
         var_confirmed=1
      else
         confirm 1 "Install customized <1>eza<0> theme"
      fi

      if [ $var_confirmed -gt 0 ]; then
         local dir="$HOME/.config/eza"
         ___print_info "Copying <1>eza theme<0>...\n"
         mkdir -p $dir
         copy_file 0 $eza_dir/theme.yml $dir
      else
         ___print_info "$skipping_\n"
      fi
   fi

   if [ $var_installed -gt 0 ]; then
      local dir="$HOME/.local/share/fonts"

      if [ ! -f "$dir/AdwaitaMonoNerdFont-Regular.ttf" ]; then

         if [ $var_installed -gt 1 ]; then
            var_confirmed=1
         else
            confirm 1 "Install <1>icon fonts<0>"
         fi

         if [ $var_confirmed -gt 0 ]; then
            ___print_info "Installing <1>Nerd fonts<0>...\n"
            7z x "$eza_dir/nerd-fonts.7z" -y "-o$dir" | sed 's/^/  7z: /'
         else
            ___print_info "$skipping_\n"
         fi
      fi
   fi
   ___cr
}

# ------------------------------------------------------------------------------
# function setup_ptyxis ()
# Installs ptyxis and/or a theme file.
# ------------------------------------------------------------------------------
function setup_ptyxis ()
{
   print_title "$var_current_category" "Install <1>Ptyxis<0> theme"

   check_and_install_optional_package "ptyxis" "ptyxis" 0
   if [ $var_installed -gt 0 ]; then
      if [ $var_installed -gt 1 ]; then
         var_confirmed=1
      else
         confirm 1 "Install customized <1>Ptyxis<0> theme"
      fi
      local ptyxis_dir="$_applications_dir/ptyxis"

      if [ $var_confirmed -gt 0 ]; then
         local dir="$HOME/.local/share/org.gnome.Ptyxis/palettes"
         ___print_info "Copying <1>Ptyxis theme<0>...\n"
         mkdir -p $dir
         copy_file 0 $ptyxis_dir/ivan-llanas.palette $dir
         copy_file 0 $ptyxis_dir/ivantu.palette $dir

         #dconf dump /org/gnome/Ptyxis/ > ptyxis-settings.dconf
         local filename="$ptyxis_dir/ptyxis-settings.dconf"
         dconf load /org/gnome/Ptyxis/ < $filename | sed 's/^/  dconf: /'
         #dconf write /org/gnome/Ptyxis/Profiles/eaac8e4e95a45ba0ede574da695104cf/opacity 0.85
      else
         ___print_info "$skipping_\n"
      fi
   fi
   ___cr
}

# ------------------------------------------------------------------------------
# function setup_terminal_profiles ()
# Imports saved terminal profiles and sets the current theme profile as default.
# ------------------------------------------------------------------------------
function setup_terminal_profiles ()
{
   print_title "$var_current_category" "Setup <1>Gnome terminal<0> profiles"
   confirm 1 "Import themed terminal profiles"
   if [ $var_confirmed -gt 0 ]; then
      local filename="$_applications_dir/gnome-terminal/gnome-terminal-profiles.dconf"
      if [ ! -f "$filename" ]; then
         not_found_message "$filename"
      else
         ___print_info "Importing profiles ($theme_color$theme_name<0>)...\n"
         local profile=${THEME_PROFILES[$theme_index]}
         # dconf dump /org/gnome/terminal/legacy/profiles:/ > gnome-terminal-profiles.dconf
         if [ "$profile" == "" ]; then
            local i=0
            ___print_warning "No themed profile for $theme_color$theme_name<0>. Assigning ${THEME_COLORS[$i]}${THEME_NAMES[$i]}<0>'s...\n"
            profile=${THEME_PROFILES[$i]}
         fi
         # sed -i 's/default\s\{0,\}=.*/default='\'$profile\'/ $filename
         dconf load  /org/gnome/terminal/legacy/profiles:/ < $filename | sed 's/^/  dconf: /'
         dconf write /org/gnome/terminal/legacy/profiles:/default "\"$profile\"" | sed 's/^/  dconf: /'
      fi
   else
      ___print_info "$skipping_\n"
   fi
   ___cr
}

# ------------------------------------------------------------------------------
# function setup_conky ()
# ------------------------------------------------------------------------------
function setup_conky ()
{
   print_title "$var_current_category" "Setup <1>Conky<0> widget"

   # Apt version of conky (1.22) is unstable and incompatible with the new widgets.
   # Conky 1.26 should be installed by the user (!!!)
   check_and_install_optional_package "conky" "conky-all" 0
   if [ $var_installed -gt 0 ]; then

      confirm 0 "Launch <1>conky<0> widget on startup"
      if [ $var_confirmed -gt 0 ]; then

         local conky_dir="$_applications_dir/conky"
         local text="Install a single [<1>1<0>] monitor Conky widget or a [<1>3<0>] monitors Conky widget [<1>1<0>/<1>3<0>]?"
         if [ $var_cfg_always_yes -gt 0 ]; then
            ___print_info "$text <1>1<0>\n"
            var_answer=1
         else
            read_answer "$text"
         fi

         if [[ $var_answer =~ $_numbers ]] && [ ! -z $var_answer ]; then
            case $var_answer in
                  1)
                  select_available_filename 1 "$conky_dir" ""
                  if [ ! -z "$var_selected_filename" ]; then
                        _create_conky_autorun "$var_selected_filename"
                  fi
                  ;;

                  3) var_selected_filename=$(realpath -s "$conky_dir/3-monitors")
                  _create_conky_autorun "$var_selected_filename"
                  ;;

                  *) ___print_error "Invalid option \"<1>$var_answer<0>\". $skipping_\n"
                  ___cr
                  return
                  ;;
            esac

            confirm 1 "Launch the <1>Conky widget<0> now"
            if [ $var_confirmed -gt 0 ]; then
                  ___print_info "Launching the <1>Conky widget<0>...\n"
                  bash "$var_selected_filename/start.sh" | sed 's/^/  bash: /'
            fi

         else
            ___print_error "Invalid option \"<1>$var_answer<0>\". $skipping_\n"
         fi
      fi
   else
      log 0 "<1>Conky<0> not installed."
   fi
   ___cr
}

# ------------------------------------------------------------------------------
# function _create_conky_autorun (conky_script_dir)
# ------------------------------------------------------------------------------
CONKY_STARTUP_DELAY_SECONDS=25
function _create_conky_autorun
{
   local conky_script_dir="$1"
   local autostart_dir="$HOME/.config/autostart"
   local filename="$autostart_dir/ivantu-conky.desktop"

   mkdir -p "$autostart_dir" | sed 's/^/  mkd: /'
   log 2 "Creating <1>$filename<0>..."
   echo "[Desktop Entry]" > "$filename"
   echo "Type=Application" >> "$filename"
   # Conky MUST be delayed to work properly.
   echo "Exec=/usr/bin/bash -c \"sleep $CONKY_STARTUP_DELAY_SECONDS && /usr/bin/bash $conky_script_dir/start.sh\"" >> "$filename"
   echo "Hidden=false" >> "$filename"
   echo "NoDisplay=false" >> "$filename"
   echo "X-GNOME-Autostart-enabled=true" >> "$filename"
   echo "Name=Ivantu Conky" >> "$filename"
   echo "Comment=Launch Conky (Ivantu)" >> "$filename"

   local widget_fonts_dir="$conky_script_dir/fonts"
   if [ -d "$widget_fonts_dir" ]; then
      ___print_info "Installing fonts...\n"
      local local_fonts_dir="$HOME/.local/share/fonts"
      mkdir -p "$local_fonts_dir"
      copy_dir 0 "$widget_fonts_dir" "$local_fonts_dir"
   fi
}

# ------------------------------------------------------------------------------
# function setup_nautilus ()
# Changes some options in Nautilus.
# ------------------------------------------------------------------------------
function setup_nautilus ()
{
   print_title "$var_current_category" "Setup <1>Nautilus<0> (Files)"
   local need_reset=0

   confirm 1 "Change <1>Nautilus settings<0>"
   if [ $var_confirmed -gt 0 ]; then
      need_reset=1

      ___print_info "Setting Icons size...\n"
      # gsettings set org.gnome.nautilus.icon-view default-zoom-level 'medium' | sed 's/^/  gs: /'
      gsettings set org.gnome.nautilus.icon-view default-zoom-level 'large' | sed 's/^/  gs: /'

      ___print_info "Adding Size row...\n"
      gsettings set org.gnome.nautilus.icon-view captions "['size']" | sed 's/^/  gs: /'
      # gsettings set org.gnome.nautilus.icon-view captions "['size', 'date_modified']"
      # More alternative text attributes include 'type', 'owner', 'group', 'permissions', and 'mime_type'.

      ___print_info "Disabling Recent files...\n"
      gsettings set org.gnome.desktop.privacy remember-recent-files false | sed 's/^/  gs: /'

      local filename="$HOME/.config/gtk-3.0/settings.ini"
      if [ ! -f "$filename" ]; then
         ___print_info "Hiding Recent files entry...\n"
         echo "[Settings]" > "$filename"
         echo "gtk-recent-files-max-age=0" >> "$filename"
         echo "gtk-recent-files-enabled=FALSE" >> "$filename"
      fi
   fi

   if [ -f "$HOME/.local/share/nautilus-python/extensions/nautilus-copy-path.py" ]; then
      log 0 "<1>nautilus-copy-path<0> already installed."
   else
      confirm 1 "Install <1>nautilus-copy-path<0> extension"
      if [ $var_confirmed -gt 0 ]; then
         need_reset=1
         log 2 "Installing packages <1>python3-nautilus, python3-gi, make..."
         sudo apt install -y python3-nautilus python3-gi make | sed 's/^/  apt\*: /'
         local dir="$_applications_dir/nautilus-copy-path"
         cd "$dir"
         log 2 "Installing <1>nautilus-copy-path<0> extension..."
         make install | sed 's/^/  make\*: /'
      fi

      if [ $need_reset -gt 0 ]; then
         ___print_info "Resetting Nautilus...\n"
         nautilus -q
      fi
   fi
   ___cr
}

# ------------------------------------------------------------------------------
# function setup_bline ()
# !!!
# ------------------------------------------------------------------------------
function setup_bline ()
{
   local module="bline"
   local bline_dir="$_applications_dir/$module"
   print_title "$var_current_category" "<1>$module<0>"

   if command -v bline 2>&1; then
      ___print_info "Module <1>$module<0> already installed. $skipping_\n"
   else

      if command -v make >/dev/null 2>&1 && command -v gcc >/dev/null 2>&1; then

         confirm 0 "Build and install module <1>$module<0>"
         if [ $var_confirmed -gt 0 ]; then

            cd "$bline_dir"
            cd src
            ___print_info "Building module <1>$module<0>...\n"
            make build
            if [[ $? -eq 0 ]]; then
               log 2 "Copying <1>bline<0> to <1>/usr/bin<0>..."
               copy_file 1 bline /usr/bin
            else
               ___print_error_bg " Error building module <1>$module<0>. "
               ___cr
            fi
         fi
      else
         ___print_info "<1>gcc<0> or <1>make<0> not available. $skipping_\n"
      fi
   fi
   cd "$_root_dir"
   ___cr
}

# ------------------------------------------------------------------------------
# function setup_gse_gdm_extension ()
# It's a gnome extension but it's treated like an application.
# ------------------------------------------------------------------------------
function setup_gse_gdm_extension ()
{
   local module="gse-gdm-extension"
   local module_dir="$_applications_dir/$module"
   local installed_module_dir="/usr/local/share/gnome-shell/extensions/gdm-extension@pratap.fastmail.fm"
   print_title "$var_current_category" "<1>$module<0>"

   if [ -d "$module_dir" ]; then

      if [ -d "$installed_module_dir" ]; then
         ___print_info "Module <1>$module<0> already installed. $skipping_\n"
      else

         confirm 0 "Install module <1>$module<0>"
         if [ $var_confirmed -gt 0 ]; then

            cd "$module_dir"
            sudo ./install.sh

         else
            ___print_info "$skipping_\n"
         fi

      fi

   else
      ___print_error_bg " Module <1>$module<0> not found. "
      ___cr
   fi
   ___cr
}
