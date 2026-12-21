## Setup

### 事前準備

1. Homebrewのインストール
  - https://brew.sh/ja/
2. Xcode command line toolをインストール
  - xcode-select --install 

### リポジトリのcloneとセットアップスクリプトの実行

```sh
git clone git@github.com:onigra/dotfiles.git
cd dotfiles

brew bundle install --file homebrew/Brewfile
./script/setup-configs.sh
./script/setup-sshbase.sh
```

## iTerm2

### フォント

[Hack](https://sourcefoundry.org/hack/)

### iterm colorscheme

[mbadolato/iTerm2-Color-Schemes](https://github.com/mbadolato/iTerm2-Color-Schemes)

## git

### diff-highlight

```sh
ln -s $(brew --prefix git)/share/git-core/contrib/diff-highlight/diff-highlight $(brew --prefix)/bin
```
