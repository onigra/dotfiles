#!/bin/sh

ensure_symlink() {
  src=$1
  dest=$2

  # destがsymlinkかどうか確認する
  if [ -L "$dest" ]; then
    # symlinkの先がsrcと一致しているか確認する
    if [ "$(readlink "$dest")" = "$src" ]; then
      return 0
    fi
    # symlinkの先がsrcと一致していない場合は削除する
    rm "$dest"
  elif [ -e "$dest" ]; then
    printf 'skip: %s exists and is not a symlink\n' "$dest" >&2
    return 1
  fi
  ln -s "$src" "$dest"
}

dotfiles="$HOME/dotfiles"
mkdir -p "$HOME/.config"

ensure_symlink "$dotfiles/.gemrc" "$HOME/.gemrc"
ensure_symlink "$dotfiles/.zshrc" "$HOME/.zshrc"
ensure_symlink "$dotfiles/.zsh" "$HOME/.zsh"

config_dirs='git nvim powerline karabiner tig tmux'
for config in $config_dirs; do
  ensure_symlink "$dotfiles/.config/$config" "$HOME/.config/$config"
done

# miseはパソコンごとに設定ファイルを用意したくなる気がするので、symlinkではなくコピーをする
cp -r $HOME/dotfiles/.config/mise $HOME/.config/mise
