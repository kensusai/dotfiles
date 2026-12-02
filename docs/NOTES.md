# NOTES — セットアップ手順・詳細メモ・チートシート

[![CI](https://github.com/kensusai/dotfiles/actions/workflows/ci.yml/badge.svg)](https://github.com/kensusai/dotfiles/actions/workflows/ci.yml)

## セットアップ(新しいマシン)

```sh
git clone https://github.com/kensusai/dotfiles.git ~/github/dotfiles
cd ~/github/dotfiles && ./install.sh
```

`install.sh` がリンク作成 → Homebrew 導入(未導入の場合)→ `brew bundle --global` → `mise install` → グローバル npm パッケージの導入まで行う。
(`git` がまだ無い新品の Mac では、最初の `git` 実行時に Command Line Tools のインストールを求められる)

## 構成

| パス | 内容 |
|---|---|
| `.zshenv` | `ZDOTDIR` を `~/.config/zsh` に向けるだけ(ホーム直下に置く唯一の zsh ファイル) |
| `.config/zsh/` | zsh — `.zprofile`: PATH、`.zshrc`: 対話シェルの設定 (starship / mise / fzf / zoxide / atuin)。プラグインは Homebrew で入れて `source` するだけ(プラグインマネージャなし) |
| `.config/git/` | `config`: git エイリアスとデフォルト設定 (delta / rerere / zdiff3 など)、`ignore`: グローバル ignore |
| `.config/tmux/` | tmux (`tmux.conf`) |
| `.config/nvim/` | Neovim — init.lua + lazy.nvim。`lazy-lock.json` でプラグインのバージョンを固定 |
| `.config/ghostty/` | Ghostty ターミナル |
| `.config/mise/` | ランタイムのバージョン定義 |
| `.Brewfile` | Homebrew パッケージ一覧 (`brew bundle --global` が読むためホーム直下) |
| `claude/` | Claude Code のグローバル設定 |
| `.github/workflows/` | CI — shellcheck と macOS 上での install.sh 検証 |

## install.sh の動作

- 設定は XDG 流に `~/.config/` 配下へ集約している。ホーム直下にリンクするのは `.zshenv` と `.Brewfile` だけ
- 旧レイアウトのリンク(`~/.zshrc` / `~/.gitconfig` / `~/.tmux.conf` など)は、このリポジトリを指すシンボリックリンクの場合のみ削除する
- `.config/` 以下は **ファイル単位** でリンクする(`~/.config` は他ツールと共有のため、ディレクトリごと置き換えない)
- `claude/` 以下は `~/.claude/` にファイル単位でリンクする(`~/.claude` には履歴などの公開できないファイルもあるため、公開してよいものだけを管理)
- リンク先に実ディレクトリがある場合はスキップする(誤って中にリンクを作らないため)
- リンクのあと、Homebrew が無ければ導入し、`brew bundle --global --no-upgrade`(不足分のインストールのみ。既存パッケージの更新はしない)と `mise install`、グローバル npm パッケージ(`NPM_GLOBALS`)のインストールを実行する
- `./install.sh --link-only` でリンク作成だけを行う(設定ファイルを追加したときの張り直しや CI 用)
- `~/.serena/serena_config.yml` があれば、Serena のダッシュボード(`web_dashboard` / `web_dashboard_open_on_launch`)を `false` にする。起動のたびにブラウザのタブが開くのを止めるため。このファイルは秘密の値を含み Serena 自身が書き換えるのでリポジトリには入れず、2つのキーだけをその場で書き換える。ファイルは Serena の初回起動で作られるため、新しいマシンでは Serena を一度起動したあとに `./install.sh --link-only` を再実行する
- 何度実行しても安全(冪等)

## マシン固有の設定・秘密情報

リポジトリは公開なので、そのマシンだけの設定や秘密情報は次のファイルに書く。どちらもリポジトリ外の実ファイルで、存在しなければ無視される。

| ファイル | 読み込み元 | 用途の例 |
|---|---|---|
| `~/.config/zsh/local.zsh` | `.zshrc` (プラグインの直前) | API トークンなどの環境変数、そのマシン専用の alias や PATH |
| `~/.config/git/local` | `.config/git/config` 末尾の `[include]` | 仕事用の `user.email`、署名鍵など。最後に読まれるので共通設定を上書きできる |

## 使っているツール

| ツール | 置き換え対象 | メモ |
|---|---|---|
| [mise](https://mise.jdx.dev) | nvm / pyenv / jenv | node・python・java のバージョン管理。プロジェクトの `.tool-versions` や `.nvmrc` も自動で読む |
| [starship](https://starship.rs) | プロンプト | |
| [eza](https://github.com/eza-community/eza) | `ls` | `ll` で Git 状態列付き、`lt` でツリー表示 |
| [bat](https://github.com/sharkdp/bat) | `cat` | シンタックスハイライト付き |
| [fd](https://github.com/sharkdp/fd) | `find` | gitignore を自動で尊重 |
| [ripgrep](https://github.com/BurntSushi/ripgrep) | `grep -r` | `rg <pattern>` |
| [fzf](https://github.com/junegunn/fzf) | — | ファジー検索。下記キーバインド参照 |
| [zoxide](https://github.com/ajeetdsouza/zoxide) | `cd` | 訪問履歴から `z <キーワード>` でジャンプ |
| [atuin](https://atuin.sh) | Ctrl-R 履歴検索 | 履歴を SQLite に保存。↑キーの挙動は変えていない |
| [delta](https://github.com/dandavison/delta) | git の diff 表示 | `git diff` / `git log -p` が見やすくなる |
| [lazygit](https://github.com/jesseduffield/lazygit) | — | git 操作の TUI |

## キーバインド(シェル)

| キー | 動作 |
|---|---|
| `Ctrl-R` | atuin で履歴検索 |
| `Ctrl-T` | fzf でカレント以下のファイルを検索してパス挿入 |
| `Esc-C` (`Alt-C`) | fzf でディレクトリを選んで移動 |
| `→` | zsh-autosuggestions の候補(グレー表示)を確定 |

## git エイリアス(主なもの)

| エイリアス | 実体 | メモ |
|---|---|---|
| `git s` / `git b` | `status` / `branch` | ブランチは更新日時順に並ぶ |
| `git sw` / `git swc` | `switch` / `switch -c` | |
| `git ci` / `git cia` / `git cian` | `commit` / `--amend` / `--amend --no-edit` | |
| `git p` | `push` | `push.autoSetupRemote` で初回 push も `-u` 不要 |
| `git pf` | `push --force-with-lease --force-if-includes` | 未取り込みのリモートコミットがあると拒否される安全な force push |
| `git rho` | `reset --hard @{upstream}` | カレントブランチをリモートの状態に合わせる |
| `git vacuum` | — | リモートで削除済み(squash merge 含む)のローカルブランチを一括削除 |
| `git logg` / `git logall` | グラフ表示の log | `logall` は全ブランチ |

## Neovim

- `init.lua` + [lazy.nvim](https://github.com/folke/lazy.nvim)。初回起動時にプラグインが自動インストールされる
- プラグイン: vim-horizon / NERDTree / fzf / coc.nvim / fugitive / commentary / gitgutter

## 日常の運用

- **設定を変えたいとき**: `~/.config` 以下やホーム直下の設定ファイルはシンボリックリンクなので、このリポジトリのファイルを直接編集して commit する
- **brew で何か入れたとき**: `brew bundle dump --global --force --no-vscode --no-npm` で `.Brewfile` に反映して commit する(`.zshrc` で同じ意味の環境変数も設定済みなので、対話シェルでは `--no-*` を省略できる)。VS Code 拡張は Settings Sync に任せ、Brewfile には入れない
- **グローバル npm パッケージを足したいとき**: mise の node に `npm install -g` し、`install.sh` の `NPM_GLOBALS` に追記する(Homebrew の node は入れない)
- **ランタイムのバージョンを変えたいとき**: `mise use -g node@24` のように実行すると `.config/mise/config.toml` が書き換わるので commit する
- **CI**: push すると GitHub Actions で shellcheck と、macOS ランナー上での `install.sh` 実行テスト(リンク検証・冪等性)が走る

## 方針メモ

- dotfiles マネージャー(chezmoi など)は、マシンが1台のうちはシンボリックリンク方式で十分という判断で見送り。2台目が増えたら [chezmoi](https://www.chezmoi.io) への移行を検討する
