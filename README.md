## 新規PCでのセットアップ

### Phase 1 — clone 前（GitHub に SSH で繋ぐ）

1. Xcode command line tool をインストール

```sh
xcode-select --install
```

2. Homebrew のインストール
  - https://brew.sh/ja/

3. dotfiles を `git clone` するのに最低限必要なもの

```sh
brew install git
brew install --cask bitwarden
```

### SSH セットアップ

- GitHub の鍵は Bitwarden 管理
- 公開鍵パス: `$HOME/.ssh/github.com/bitwarden-github-ssh-key.pub`

#### Bitwarden SSH Agent のセットアップ

1. Bitwarden Desktop を起動
2. 設定で SSH エージェントを有効化
  - https://bitwarden.com/ja-jp/help/ssh-agent/
3. ソケット確認:

```sh
test -S "$HOME/.bitwarden-ssh-agent.sock" && echo OK
```

4. clone 前のターミナルで一時的にエージェントを使う:

```sh
export SSH_AUTH_SOCK="$HOME/.bitwarden-ssh-agent.sock"
```

- 以下の `ssh -T` は **export した同じシェル**で実行する


#### SSH 関連ファイルの作成

```sh
mkdir -p ~/.ssh/github.com
chmod 700 ~/.ssh

cat <<'EOF' > ~/.ssh/config
Host *
  ControlMaster auto
  ControlPath ~/.ssh/mux-%r@%h:%p
  ControlPersist 10m
  GSSAPIAuthentication no
  StrictHostKeyChecking accept-new
  ServerAliveInterval 15
  ServerAliveCountMax 3

Host github.com
  HostName github.com
  User git
  IdentitiesOnly yes
  IdentityFile ~/.ssh/github.com/bitwarden-github-ssh-key.pub
EOF

chmod 600 ~/.ssh/config

touch ~/.ssh/github.com/bitwarden-github-ssh-key.pub
chmod 644 ~/.ssh/github.com/bitwarden-github-ssh-key.pub
```

#### Phase 1 チェックポイント

```sh
test -f ~/.ssh/config
test -s ~/.ssh/github.com/bitwarden-github-ssh-key.pub
test -S "$HOME/.bitwarden-ssh-agent.sock"
export SSH_AUTH_SOCK="$HOME/.bitwarden-ssh-agent.sock"
ssh -T git@github.com
```

期待: GitHub からの応答（`Hi <username>! You've successfully authenticated...` など）。`Permission denied` のときは公開鍵の登録・Bitwarden エージェント・`SSH_AUTH_SOCK` の export を見直す。

### dotfiles の clone

```sh
git clone git@github.com:onigra/dotfiles.git ~/dotfiles
```

### Phase 2 — clone 後

- 各種 config

```sh
./dotfiles/script/setup-configs.sh
```

- brew bundle

```sh
brew bundle --file ~/dotfiles/homebrew/Brewfile
```

- Karabiner-Elements
  - アプリを起動し、システム設定で `入力監視` と `アクセシビリティ` の権限を許可する

- mise install

```sh
mise trust ~/.config/mise/config.toml
mise install -y
```

- デフォルトシェルを homebrew でインストールした zsh にする

```sh
chsh -s $(brew --prefix zsh)/bin/zsh
```

- gh login

```sh
gh auth login
```

- neovim

```sh
./dotfiles/script/setup-nvim.sh
```

- git の署名鍵の設定

```sh
./dotfiles/script/create-allowed_signers.sh
```

- diff-highlight の設定

```sh
ln -sf "$(brew --prefix git)/share/git-core/contrib/diff-highlight/diff-highlight" "$(brew --prefix)/bin/diff-highlight"
```

- tmux（TPM とプラグイン）

```sh
./dotfiles/script/setup-tmux.sh
```

- プラグインを追加・更新するときは tmux 内で `prefix + I`（install） / `prefix + U`（update）

### iTerm2

```sh
./dotfiles/script/setup-iterm2.sh
```

- GUI で同じことをする場合は `Settings → General → Preferences` の「Load preferences from a custom folder」で `~/dotfiles/iterm2` を指定する
- 設定を編集したあと dotfiles に保存したいときは、 `Settings → General → Settings` の「Save changes」を  `Automatically` にする

#### フォントに関する注意

- Hack Nerd Font は Phase 2 の `brew bundle` で入る
- Homebrew Cask で入れたフォントには `com.apple.quarantine`（検疫）が残ることがある
- その状態では、 iTerm2 のフォント一覧に載らない／選べないことがあるので、入れたあとに下記コマンドを叩く & iTerm2 再起動で選べるようになる（たぶん）
- また、Hack Nerd Font はフォントブック（Font Book）には出てこない

```sh
xattr -dr com.apple.quarantine ~/Library/Fonts/HackNerdFont*.ttf
```

#### 確認

```sh
./dotfiles/script/doctor.sh
```

## Cursorのsetup

```sh
./dotfiles/script/setup-cursor.sh
```

- cursor command のインストール
  - Command Palette で `Shell Command: Install 'grok-build' command in PATH`

## 後回しでOK

- solargraph のインストール（時間がかかる）

```sh
./dotfiles/script/install-solargraph.sh
```
