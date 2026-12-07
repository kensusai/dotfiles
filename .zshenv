# The only zsh file kept in $HOME: point zsh at ~/.config/zsh for everything else
export ZDOTDIR="$HOME/.config/zsh"

# Personal commands linked from the dotfiles repository (and tools such as uv).
# Set here rather than in .zprofile so every shell has it, including the
# non-login shells that tmux panes, editors and scripts start.
export PATH="$HOME/.local/bin:$PATH"
