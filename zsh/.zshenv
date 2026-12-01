# =========================================================
# XDG Base Directories
# =========================================================

export XDG_CONFIG_HOME="$HOME/.config"
export XDG_CACHE_HOME="$HOME/.cache"
export XDG_DATA_HOME="$HOME/.local/share"
export XDG_STATE_HOME="$HOME/.local/state"


# =========================================================
# Local Bin
# =========================================================
export PATH="$PATH:$HOME/.local/bin"

# =========================================================
# Dev Base Directories
# =========================================================

export DEV="$HOME/dev"
export BUILDS="$HOME/dev/builds"
export PROJECTS="$HOME/dev/projects"


# =========================================================
# Android
# =========================================================

export ANDROID_HOME=$HOME/Android/Sdk
export ANDROID_AVD_HOME=$XDG_CONFIG_HOME/.android/avd
export PATH="$PATH:$ANDROID_HOME/emulator"
export PATH="$PATH:$ANDROID_HOME/platform-tools"
export PATH="$PATH:$ANDROID_HOME/cmdline-tools/latest/bin"


# =========================================================
# Flutter
# =========================================================

export PATH="$PATH:$BUILDS/flutter/bin"
export CHROME_EXECUTABLE=$(which zen-browser)


# =========================================================
# Editor
# =========================================================

export EDITOR='nvim'


# =========================================================
# Rust
# =========================================================

if [ -f "$HOME/.cargo/env" ]; then
    source "$HOME/.cargo/env"
fi

export CARGO_TERM_COLOR=never


