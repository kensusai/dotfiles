#!/bin/bash -eu

cd "$(dirname "$0")"
DOTFILES_DIR="$(pwd)"

echo "Create dotfile links."

# Files that have to live directly in $HOME. Everything else goes under ~/.config.
#   .zshenv   : sets ZDOTDIR so the rest of the zsh config is read from ~/.config/zsh
#   .Brewfile : read by `brew bundle --global`
HOME_FILES=(.zshenv .Brewfile)
for dotfile in "${HOME_FILES[@]}"; do
    # Linking onto a real directory would create the link inside it, so skip
    if [[ -d "$HOME/$dotfile" && ! -L "$HOME/$dotfile" ]]; then
        echo "skip: $HOME/$dotfile is a real directory" >&2
        continue
    fi
    ln -snfv "$DOTFILES_DIR/$dotfile" "$HOME/$dotfile"
done

# ~/.config is shared with other tools, so link file by file instead of the whole directory
find .config -type f | while read -r file; do
    mkdir -p "$HOME/$(dirname "$file")"
    ln -snfv "$DOTFILES_DIR/$file" "$HOME/$file"
done

# Claude Code global settings
# (~/.claude also holds private files such as history, so only the public parts live in claude/)
find claude -type f | while read -r file; do
    mkdir -p "$HOME/$(dirname ".$file")"
    ln -snfv "$DOTFILES_DIR/$file" "$HOME/.$file"
done

# Remove links created by the pre-XDG layout.
# Only symlinks that point into this repository are removed; real files are left alone.
LEGACY_LINKS=(.zshrc .zprofile .gitconfig .gitignore_global .tmux.conf .gitignore .github)
for dotfile in "${LEGACY_LINKS[@]}"; do
    dest="$HOME/$dotfile"
    [[ -L "$dest" ]] || continue
    case "$(readlink "$dest")" in
        "$DOTFILES_DIR"/*) rm -v "$dest" ;;
    esac
done

echo "Success"
