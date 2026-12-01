# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# =========================================================
# History
# =========================================================

HISTFILE="$XDG_CACHE_HOME/zsh/history"
HISTSIZE=100000
SAVEHIST=100000

setopt APPEND_HISTORY
setopt SHARE_HISTORY
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_SPACE
setopt HIST_EXPIRE_DUPS_FIRST
setopt HIST_FIND_NO_DUPS

# =========================================================
# Shell behaviour
# =========================================================

setopt AUTOCD
setopt NOBEEP
setopt NUMERIC_GLOB_SORT  # sort file10 after file9, not after file1
setopt AUTO_MENU MENU_COMPLETE # autocmp first menu match
setopt NO_CASE_GLOB NO_CASE_MATCH # make cmp case insensitive
setopt GLOBDOTS # include dotfiles
setopt EXTENDED_GLOB # match ~ # ^

# =========================================================
# Completion
# =========================================================

# Load completion system
autoload -Uz compinit

# Initialize completion with cached metadata file
compinit -d "$XDG_CACHE_HOME/zsh/zcompdump"

# Enable interactive completion menu selection
zstyle ':completion:*' menu select

# Make completion case-insensitive
# Example: "doc" can complete to "Documents"
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'  # lowercase input matches upper and lower


# =========================================================
# Bindings
# =========================================================

bindkey -v
bindkey "^H" backward-delete-char
bindkey "^?" backward-delete-char


# =========================================================
# Aliases
# =========================================================

alias grep='grep --color=auto'
alias paru='paru --assume-installed cargo'
alias ls='ls -a'
alias icat="viu"
alias v="nvim"
alias svgtoqml="/lib/qt6/bin/svgtoqml"
alias py="python"
alias cp="rsync -ah --progress"
alias sleep="systemctl suspend"

# =========================================================
# Utility
# =========================================================

function pyenv() {
  if [[ "$1" == "exit" ]]; then
    deactivate
  else
    source "$DEV/python_env/bin/activate"
  fi
}

function wal() {
  local wallpaper
  if [ -z "$1" ]; then
    wallpaper="$(find -H ~/Pictures/Wallpapers -maxdepth 1 -type f | shuf -n 1)"
    echo "Selected random wallpaper $wallpaper"
  else 
    wallpaper=$(realpath -- "$1")
  fi

  qs ipc call wallpaper set "$wallpaper"
}

function ires() {
  identify -format "%wx%h\n" "$1"
}

function iresize() {
  local input="$1"
  magick "$input" -resize 1920x1080 "${input%.*}_1920x1080.${input##*.}"
}

function ecp() {
	"$@" 2> >(tee /dev/stderr | wl-copy)
}

function cool() {
  local cooler_boost="/sys/devices/platform/msi-ec/cooler_boost"
  if [ -z "$1" ]; then
    cat "$cooler_boost"
  else  
  	echo $1 | sudo tee "$cooler_boost"
  fi
}

function shift-mode() {
	if [[ "$1" == "list" ]]; then
		cat /sys/devices/platform/msi-ec/available_shift_modes
	elif [[ "$1" == "" ]]; then
		cat /sys/devices/platform/msi-ec/shift_mode
	else
		echo "$1" | sudo tee /sys/devices/platform/msi-ec/shift_mode
		echo ""
	fi
}

function ssh-start() {
  eval "$(ssh-agent -s)"
}

function for-file() {
	local p=$1
	shift
	find "$p" | fzf --multi | while IFS= read -r file; do "$@" "$file"; done	
}

function update-mirrors() {
	sudo reflector --verbose -l 20 -p https -c SG,JP --sort rate --save /etc/pacman.d/mirrorlist
}

function cargo_set_build_dir() {
  local retcode=0
  
  for crate in "$@"; do
    if [ ! -d "$crate" ]; then
        echo "Could not find crate $crate: No such directory" 
        retcode=1
        continue
    fi

    if [ -f "$crate/.cargo/config.toml" ]; then
        echo "Failed to create $crate/.cargo/config.toml: File already exists"
        retcode=1
        continue
    fi 

    local name=$(basename "$crate")
    mkdir -p "$crate/.cargo" 
    cat > "$crate/.cargo/config.toml" <<EOF
[build]
target-dir = "$BUILDS/$name"
EOF

  done

  return retcode
}

function cargo() {
    command cargo "$@"
    local exit_code=$?

    if [[ $exit_code -eq 0 && "$1" == "new" ]]; then
      local project_path="${@: -1}"
      local name="${project_path:t}"      

      command mkdir -p "$project_path/.cargo"

      while (($#)); do
          case "$1" in
              --name)
                  name="$2"
                  shift 2
                  ;;
              *)
                  shift
                  ;;
          esac
      done 

        cat > "$project_path/.cargo/config.toml" <<EOF
[build]
target-dir = "$BUILDS/$name"
EOF

        command rm -rf "$project_path/target"
    fi


    return $exit_code
}

# =========================================================
# Prompt
# =========================================================

if [ -f "$PROJECTS/powerlevel10k/powerlevel10k.zsh-theme" ]; then
   source "$PROJECTS/powerlevel10k/powerlevel10k.zsh-theme"
fi

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

# =========================================================
# Fzf
# =========================================================

# Set up fzf key bindings and fuzzy completion
source <(fzf --zsh)


# =========================================================
# NVM
# =========================================================

# Set up Node Version Manager (nvm)
if [ -f /usr/share/nvm/init-nvm.sh ]; then
   source /usr/share/nvm/init-nvm.sh
fi


