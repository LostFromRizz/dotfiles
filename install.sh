#!/usr/bin/env bash

path="$(pwd)"

function show_help() {
  printf "%s\n" \
      "USAGE: [OPERATION] [OPTIONS] PACKAGE" \
      " "\
      "[OPERATION]"\
      "    -s          Installs the PACKAGE" \
      "    -x          Remove the PACKAGE" \
      "    -i          Reinstalls the PACKAGE (like -d followed by -s)" \
      "    -h          Show this help"\
      " "\
      "[OPTIONS]"\
      "    -t          Target directory to install the PACKAGE in (defaults to the parent directory)"\
      "    -n          Name of the PACKAGE (defaults to PACKAGE string)"\
      "    -e          Install each file individually instead of symlinking the PACKAGE to TARGET"
}

declare -A default_targets

default_targets["nvim"]="$HOME/.config"
default_targets["matugen"]="$HOME/.config"
default_targets["ghostty"]="$HOME/.config"
default_targets["hypr"]="$HOME/.config"
default_targets["quickshell"]="$HOME/.config"
default_targets["zsh"]="$HOME"
default_targets["Wallpapers"]="$HOME/Pictures"

# parent_dir="$(dirname $PWD)"

function install_pkgs() {
  local OPTIND=1
  local target_path=""
  local package_name=""
  local for_each=false

  while getopts "t:n:e" opt; do
    case "$opt" in
        t) target_path="${OPTARG}";;
        n) package_name="${OPTARG}";;
        e) for_each=true;;        
        \?)
            echo "Invalid option: -$OPTARG" >&2
            exit 1
            ;;
    esac
  done 

  shift $((OPTIND - 1))

  for pkg in "$@"; do
    echo "$pkg"
  done

}
# function install_package() {
#   local target_path=""
#   local package_name=""
#   local for_each=false
#
#   while getopts "t:T:n:N:eE" opt; do
#     case "$opt" in
#         t | T) target_path="$OPTARG";;
#         n | N) package_name="$OPTARG";;
#         e | E) for_each=true;;        
#         *)
#             echo "Invalid option" >&2
#             exit 1
#             ;;
#     esac
#   done
#
#   shift $((OPTIND - 1))
#
#   local package="${1:-}"
#   local package_path="$PWD/$package"
#
#   if ! [[ -d "$package_path" ]] then
#     echo "\"$package\" is not a package" >&2
#     exit 1
#   fi
#
#   package_name=${package_name:-$package}
#   target_path="${target_path:-${default_targets[$package]:-$parent_dir}}"
#
#
#   if [[ $for_each == true ]]; then
#     while IFS= read -r -d '' file; do
#       local file_name=$(basename "$file")
#       local target_file_path="$target_path/$file_name"
#       echo "Installing "$file_name" to $target_file_path"
#       ln -snf "$file" "$target_file_path"
#     done < <(find "$package_path" -mindepth 1 -maxdepth 1 -print0)
#     return
#   fi
#
#
#   target_path="$target_path/$package_name"
#   echo "Installing $package to $target_path"
#   ln -snf "$package_path" "$target_path"
#
#
# }

if (( $# == 0 )); then
    show_help
    exit 1
fi

if [[ "${1:0:1}" != "-" ]]; then
    echo "Invalid option: $1" >&2
    show_help
    exit 1
fi

getopts ":sxih" opt

case "$opt" in
    s)  
      install_pkgs "${@:2}"
      exit 0
      ;;
    x) 
      echo "Remove" 
      exit 0
      ;;
    i) 
      echo "Reinstall" 
      exit 0
      ;;
    h) 
      show_help; 
      exit 0 
      ;;
    \?)
        echo "Invalid option: -$OPTARG" >&2
        show_help
        exit 1
        ;;
esac
