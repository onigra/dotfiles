#!/bin/sh

ln -s $HOME/dotfiles/.gemrc $HOME/.gemrc
ln -s $HOME/dotfiles/.zshrc $HOME/.zshrc
ln -s $HOME/dotfiles/.zsh $HOME/.zsh

config_dirs='git nvim powerline karabiner tig tmux'
for config in $config_dirs; do
  ln -s "$HOME/dotfiles/.config/$config" "$HOME/.config/$config"
done

# miseはパソコンごとに設定ファイルを用意したくなる気がするので、symlinkではなくコピーをする
cp -r $HOME/dotfiles/.config/mise $HOME/.config/mise
