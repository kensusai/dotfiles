#!/bin/bash -eu

cd "$(dirname "$0")"
DOTFILES_DIR="$(pwd)"

echo "Create dotfile links."

# ホーム直下のドットファイルをリンクする (.config は下で個別に処理)
for dotfile in .??*; do
    case $dotfile in
        .git | .config | .claude) continue ;;
    esac
    # リンク先が実ディレクトリの場合、中にリンクが作られてしまうためスキップする
    if [[ -d "$HOME/$dotfile" && ! -L "$HOME/$dotfile" ]]; then
        echo "skip: $HOME/$dotfile is a real directory" >&2
        continue
    fi
    ln -snfv "$DOTFILES_DIR/$dotfile" "$HOME/$dotfile"
done

# ~/.config は他ツールと共有のため、ディレクトリごとリンクせずファイル単位でリンクする
find .config -type f | while read -r file; do
    mkdir -p "$HOME/$(dirname "$file")"
    ln -snfv "$DOTFILES_DIR/$file" "$HOME/$file"
done

# Claude Code のグローバル設定
# (~/.claude には履歴などの公開できないファイルもあるため、公開してよいものだけ claude/ で管理する)
find claude -type f | while read -r file; do
    mkdir -p "$HOME/$(dirname ".$file")"
    ln -snfv "$DOTFILES_DIR/$file" "$HOME/.$file"
done

echo "Success"
