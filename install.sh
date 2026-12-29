#!/bin/bash -eu
#
# Set up this machine from the dotfiles repository. Safe to run repeatedly.
#
#   ./install.sh              link dotfiles, then install Homebrew packages and mise runtimes
#   ./install.sh --link-only  only (re)create the links

LINK_ONLY=false
case "${1:-}" in
    "") ;;
    --link-only) LINK_ONLY=true ;;
    *)
        echo "usage: $0 [--link-only]" >&2
        exit 2
        ;;
esac

cd "$(dirname "$0")"
DOTFILES_DIR="$(pwd)"

echo "==> Create dotfile links."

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

# Personal commands. ~/.local/bin also holds binaries other installers put there, so link file by file
find .local/bin -type f | while read -r file; do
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

# Serena (MCP server) opens its dashboard in a browser tab every time it starts, which piles up
# tabs across Claude Code sessions. Its config holds a secret and is rewritten by Serena itself,
# so it is not kept in this repository; only these two keys are switched off in place.
# The file appears after Serena's first run, so rerun this script once on a new machine.
SERENA_CONFIG="$HOME/.serena/serena_config.yml"
if [[ -f "$SERENA_CONFIG" ]]; then
    echo "==> Disable the Serena dashboard."
    sed -i '' -E 's/^(web_dashboard|web_dashboard_open_on_launch): true$/\1: false/' "$SERENA_CONFIG"
fi

if "$LINK_ONLY"; then
    echo "Success (links only)"
    exit 0
fi

# macOS turns a double space into ". " by default, which gets in the way when typing.
# Running apps pick the change up after they are restarted.
echo "==> Disable the double-space period shortcut."
defaults write -g NSAutomaticPeriodSubstitutionEnabled -bool false

find_brew() {
    local candidate
    for candidate in /opt/homebrew/bin/brew /usr/local/bin/brew; do
        if [[ -x "$candidate" ]]; then
            echo "$candidate"
            return 0
        fi
    done
    return 1
}

if ! BREW="$(find_brew)"; then
    echo "==> Install Homebrew."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    BREW="$(find_brew)"
fi
eval "$("$BREW" shellenv)"

# Install what is missing from ~/.Brewfile. Upgrading is left to an explicit `brew upgrade`.
echo "==> Install Homebrew packages."
brew bundle --global --no-upgrade

# zsh's compinit refuses completion directories whose parent is group-writable,
# which would make it prompt on every shell start once zsh-completions is in fpath
chmod go-w "$HOMEBREW_PREFIX/share"

# Run from $HOME so only the global config (~/.config/mise/config.toml) applies
echo "==> Install mise runtimes."
(cd "$HOME" && mise install)

# Global npm CLIs belong to the mise-managed node. They are not in the Brewfile because
# `brew bundle` would install Homebrew's own node just to run npm.
# npm@12 replaces the npm 11 bundled with node 24, to stay on the current npm major.
NPM_GLOBALS=(npm@12 @anthropic-ai/claude-code @openai/codex)
# npm 12 skips install scripts by default, and claude-code downloads its native binary
# in one, so without this `claude` fails with "native binary not installed".
NPM_ALLOW_SCRIPTS=@anthropic-ai/claude-code
echo "==> Install global npm packages."
for package in "${NPM_GLOBALS[@]}"; do
    if (cd "$HOME" && mise exec -- npm ls -g "$package" >/dev/null 2>&1); then
        echo "Using $package"
    else
        (cd "$HOME" && mise exec -- npm install -g --allow-scripts="$NPM_ALLOW_SCRIPTS" "$package")
    fi
done

echo "Success"
