#################
# 環境変数・PATH
#################

# 重複パスを登録しない（以降の path 追記の前に実行）
typeset -U path cdpath fpath manpath PATH

path=(
  "/usr/bin"
  "/usr/sbin"
  "/bin"
  "/sbin"
)

# $PATH に homebrew でインストールしたものを追加する
eval "$(/opt/homebrew/bin/brew shellenv)"

path+=("$HOME/.local/bin")

# brew install の時に勝手にアップデートしないようにする
export HOMEBREW_NO_AUTO_UPDATE=1

# LANG
export LANG=ja_JP.UTF-8
export LESSCHARSET=utf-8
export LC_MESSAGES=en_US.UTF-8

# EDITOR
export EDITOR="nvim"
# EDITOR=nvim のとき zsh は Vi キーバインドになるため、Emacs (Ctrl-a/e など) を明示
bindkey -e

# 単語区切りの調整
# http://polamjag.hatenablog.jp/entry/2013/11/19/003727
export WORDCHARS="*?_-.[]~&;=!#$%^(){}<>"

# less
# colordiffの結果をパイプでlessとかに渡すとおかしなことになるので、
# -Rを付けるとちゃんとカラー表示される。
export LESS="-R"

# Bitwardenデスクトップアプリ ssh agent連携
# https://bitwarden.com/help/ssh-agent/
_bw_ssh_agent_sock="$HOME/.bitwarden-ssh-agent.sock"
if [[ -S "$_bw_ssh_agent_sock" ]]; then
  export SSH_AUTH_SOCK="$_bw_ssh_agent_sock"
fi
unset _bw_ssh_agent_sock

#################
# 基本設定・履歴
#################
setopt prompt_subst
setopt nobeep
setopt list_types
setopt auto_list
setopt auto_menu
setopt hist_verify
setopt auto_param_slash
setopt mark_dirs
setopt null_glob
setopt nonomatch # http://shirusu-ni-tarazu.hatenablog.jp/entry/2013/01/18/034233

export HISTFILE=~/.zsh_history
export HISTSIZE=10000
export SAVEHIST=10000
setopt hist_ignore_dups
setopt share_history
setopt hist_ignore_space

# 不要なコマンドを残さない
# http://mollifier.hatenablog.com/entry/20090728/p1
zshaddhistory() {
  local line=${1%%$'\n'}
  local cmd=${line%% *}

  [[  ${cmd} != (l|l[sal])
      && ${cmd} != (cd)
      && ${cmd} != (r[m])
  ]]
}

ulimit -n 1024

#################
# 補完
#################
autoload -Uz colors; colors
autoload -Uz compinit
# 24時間以内の .zcompdump なら検証を省略（壊れたときは rm ~/.zcompdump*）
if [[ -n ${HOME}/.zcompdump(#qN.mh+24) ]]; then
  compinit -C
else
  compinit
fi

_dircolors_file="$HOME/.zsh/dircolors.256dark"
if [[ -f "$_dircolors_file" ]]; then
  eval "$(gdircolors -b "$_dircolors_file")"
else
  eval "$(gdircolors)"
fi
unset _dircolors_file

zstyle ':completion:*:default' list-colors ${(s.:.)LS_COLORS} # Tab補完で表示される候補の色をlsと同じ色にする
zstyle ':completion:*:default' menu select=1
zstyle :compinstall filename '~/.zshrc'

# http://d.hatena.ne.jp/ganaware/20130514/1368501120
# ほとんどの補完の定義を削除する。
# special contexts の定義のみ残す (see: man zshcompsys)
fix_comp_assoc() {
  local var=$1
  shift
  for key in "$argv[@]"; do
    case $key in
    -redirect-,\<,*) unset "${var}[$key]";;
    -redirect-,\>,*) unset "${var}[$key]";;
    -value-,-*) ;;
    -value-,*) unset "${var}[$key]";;
    -*) ;;
    *) unset "${var}[$key]";;
    esac
  done
}

# fix_comp_assoc _comps        "${(k)_comps[@]}"
fix_comp_assoc _services     "${(k)_services[@]}"
fix_comp_assoc _patcomps     "${(k)_patcomps[@]}"
fix_comp_assoc _postpatcomps "${(k)_postpatcomps[@]}"

#################
# 外部ツール
#################
eval "$(mise activate zsh)"

if command -v fzf >/dev/null 2>&1; then
  source <(fzf --zsh)
fi

#################
# alias
#################
source "$HOME/.zsh/alias.zsh"
source "$HOME/.zsh/fzf_alias.zsh"

#################
# プロンプト
#################
# 参考リンク
# http://www.sakito.com/2011/11/zsh.html

autoload -Uz vcs_info

### Base
l_prompt="%{${fg_bold[red]}%} $ %{${reset_color}%}"
r_prompt="%F{blue} %D{%Y-%m-%d %H:%M:%S %Z} %1(v|%F{red}%1v%f|) %{${fg_bold[green]}%}[%(5~,%-2~/.../%2~,%~)] %{${reset_color}%}"

# 入力ミス時に出るやつ
s_prompt="%{${fg_bold[yellow]}%}%r is correct? [Yes, No, Abort, Edit]:%{${reset_color}%}"

### root
root_l_prompt="%{${fg_bold[red]}%}% root %{${reset_color}%}"

# rootユーザ時(太字にし、アンダーバーをつける)
if [ ${UID} -eq 0 ]; then
  l_prompt="%B%U${l_prompt}%u%b"
  root_l_prompt="%B%U${root_l_prompt}%u%b"
  r_prompt="%B%U${r_prompt}%u%b"
  s_prompt="%B%U${s_prompt}%u%b"
fi

PROMPT=$l_prompt       # 通常のプロンプト
PROMPT2=$root_l_prompt # セカンダリのプロンプト(コマンドが2行以上の時に表示される)
RPROMPT=$r_prompt      # 右側のプロンプト
SPROMPT=$s_prompt      # スペル訂正用プロンプト

# vcs_info
# http://d.hatena.ne.jp/mollifier/20090814/p1
zstyle ':vcs_info:*' formats '(%b)'
zstyle ':vcs_info:*' actionformats '(%b)[%a]'
zstyle ':vcs_info:git:*:-all-' command git

precmd () {
  psvar=()
  LANG=en_US.UTF-8 vcs_info
  [[ -n "$vcs_info_msg_0_" ]] && psvar[1]="$vcs_info_msg_0_"
}
