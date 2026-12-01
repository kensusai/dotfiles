# PATH additions live here (login shells); interactive setup is in .zshrc

# pnpm
export PNPM_HOME="$HOME/Library/pnpm"
export PATH="$PNPM_HOME:$PATH"

# Flutter SDK
export PATH="$HOME/development/flutter/bin:$PATH"

# coursier (Scala)
export PATH="$PATH:$HOME/Library/Application Support/Coursier/bin"
