# Homebrew
eval "$(/opt/homebrew/bin/brew shellenv)"

# mise (ランタイム管理: node, python, java など。バージョンは ~/.config/mise/config.toml)
eval "$(mise activate zsh)"

# pnpm
export PNPM_HOME="$HOME/Library/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME:"*) ;;
  *) export PATH="$PNPM_HOME:$PATH" ;;
esac
# pnpm end

# alias
alias ls='eza --classify'
alias ll='eza -la --classify --git'
alias lt='eza --tree --level=2'
alias cat='bat --paging=never'

alias vi="nvim"
alias vim="nvim"
alias view="nvim -R"

alias claude-yoro="claude --dangerously-skip-permissions"

# setopt
setopt nonomatch

setopt no_beep  # 音を鳴らさない

setopt auto_pushd  # ディレクトリの移動にpushd
setopt pushd_ignore_dups  # 上記で、重複は削除
setopt auto_cd  # 一致するディレクトリに cdなしで移動できる

setopt hist_ignore_dups  # 直前と同じコマンドは履歴に追加しない
setopt share_history  # 他のzshで履歴を共有する
setopt inc_append_history  # 即座に履歴を保存する

# history
export HISTFILE=~/.zsh_history  # 履歴をメモリだけでなく、ファイルにも保存する
export HISTSIZE=10000  # メモリに保存する履歴サイズ
export SAVEHIST=10000  # ファイルに保存する履歴サイズ


### Added by Zinit's installer
if [[ ! -f $HOME/.local/share/zinit/zinit.git/zinit.zsh ]]; then
    print -P "%F{33} %F{220}Installing %F{33}ZDHARMA-CONTINUUM%F{220} Initiative Plugin Manager (%F{33}zdharma-continuum/zinit%F{220})…%f"
    command mkdir -p "$HOME/.local/share/zinit" && command chmod g-rwX "$HOME/.local/share/zinit"
    command git clone https://github.com/zdharma-continuum/zinit "$HOME/.local/share/zinit/zinit.git" && \
        print -P "%F{33} %F{34}Installation successful.%f%b" || \
        print -P "%F{160} The clone has failed.%f%b"
fi

source "$HOME/.local/share/zinit/zinit.git/zinit.zsh"
autoload -Uz _zinit
(( ${+_comps} )) && _comps[zinit]=_zinit

# Load a few important annexes, without Turbo
# (this is currently required for annexes)
zinit light-mode for \
    zdharma-continuum/zinit-annex-as-monitor \
    zdharma-continuum/zinit-annex-bin-gem-node \
    zdharma-continuum/zinit-annex-patch-dl \
    zdharma-continuum/zinit-annex-rust

### End of Zinit's installer chunk

# plugins
zinit light zsh-users/zsh-completions  # 補完定義の追加

autoload -Uz compinit && compinit

zinit light zsh-users/zsh-autosuggestions  # 履歴からグレー表示で入力候補を提案 (→で確定)
zinit light zsh-users/zsh-syntax-highlighting  # コマンドラインの色付け (最後にロードする)

# zoxide (訪問履歴からのディレクトリジャンプ: z <キーワード>)
eval "$(zoxide init zsh)"

# fzf (Ctrl-T: ファイル検索, Alt-C: ディレクトリ移動)
export FZF_DEFAULT_COMMAND='fd --type f --hidden --exclude .git'
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_ALT_C_COMMAND='fd --type d --hidden --exclude .git'
for _fzf in /opt/homebrew/opt/fzf /usr/local/opt/fzf; do
    if [[ -d $_fzf/shell ]]; then
        source "$_fzf/shell/key-bindings.zsh"
        source "$_fzf/shell/completion.zsh"
        break
    fi
done
unset _fzf

# atuin (Ctrl-R: 履歴検索。fzfより後にロードしてCtrl-Rを上書きする)
eval "$(atuin init zsh --disable-up-arrow)"

# prompt
eval "$(starship init zsh)"
export PATH="$HOME/development/flutter/bin:$PATH"

# Claude Code: trigger auto-compaction earlier (only lowering works; default ~80%)
export CLAUDE_AUTOCOMPACT_PCT_OVERRIDE=75
