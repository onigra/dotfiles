# Mac 新規セットアップ README 改善（設計）

## 背景・問題

Mac 初期化後、README の手順をコピペで実行した際に次の地点で詰まった。

| 症状 | 原因 |
|------|------|
| SSH 関連の準備ができない | `~/.ssh` が無い状態で `chmod 700 ~/.ssh` を実行している。公開鍵・`config` の作成順が分かりにくい |
| `ssh -T git@github.com` が通らない | Bitwarden SSH エージェント未有効・未起動のため `SSH_AUTH_SOCK` が未設定。README 上は「有効化しておく」だけで、**いつ・どのシェルで** export するかが無い |
| `create-allowed_signers.sh` 失敗 | clone 後に実行するが、公開鍵ファイル未作成・プレースホルダのままの可能性。`setup-configs` 前後の前提が書かれていない |
| `brew bundle` で font 失敗 | Brewfile が `brew "font-hack-nerd-font"` だが、Homebrew 上は **Cask**（`font-hack-nerd-font (Cask)`） |

## ゴール・非ゴール

### ゴール

- README を **Phase 1（clone 前）** と **Phase 2（clone 後）** に分割し、コピペブロックの順序だけで初期化が完走できるようにする
- 上記4問題を、**新規セットアップ用スクリプトを増やさず** 手順とチェックポイントで防ぐ
- Brewfile の font 宣言を修正し、`brew bundle` が通るようにする

### 非ゴール

- `bootstrap.sh` / `preflight-ssh.sh` などの自動化スクリプト追加
- `doctor.sh` / `create-allowed_signers.sh` のロジック変更（README と注記で十分な範囲）
- 公開鍵の Bitwarden からの自動取得

## 方針

採用: **README 見出しを Phase 1 / Phase 2 に分割**（brainstorming で合意した案 B）。

- Phase 1: GitHub SSH clone に必要な最小セット（Bitwarden エージェント・`~/.ssh`・公開鍵・検証）
- Phase 2: 既存のセットアップスクリプト列を整理し、依存関係を明示

`sshconfigbase` はリポジトリ内の参照用。clone 前に必要なため **README の heredoc は残す**。末尾に「内容は `sshconfigbase` と同一」と1行注記し、二重管理の意図を明示する。

## Phase 1 — clone 前

### 1.1 Homebrew まわり（既存を微修正）

1. `xcode-select --install`
2. Homebrew インストール（https://brew.sh/ja/）
3. 最低限パッケージ:

```sh
brew install git
brew install --cask bitwarden
```

（`brew install git bitwarden` は formula 扱いになりうるため分離。）

### 1.2 Bitwarden SSH エージェント

手順:

1. Bitwarden Desktop を起動
2. 設定で SSH エージェントを有効化  
   - https://bitwarden.com/ja-jp/help/ssh-agent/
3. ソケット確認:

```sh
test -S "$HOME/.bitwarden-ssh-agent.sock" && echo OK
```

4. **clone 前のターミナル**で一時的にエージェントを使う（README 内コードブロックのみ。ファイルは追加しない）:

```sh
export SSH_AUTH_SOCK="$HOME/.bitwarden-ssh-agent.sock"
```

注記:

- clone 後は `~/dotfiles/.zshrc` を symlink すると、新しい zsh ではソケット存在時に自動 export される
- Phase 1 の検証は **上記 export をした同じシェル**で行う

### 1.3 SSH ディレクトリ・config・公開鍵

**順序（バグ修正）**: `mkdir` → `chmod` → `config` → `github.com` 用ディレクトリ → 公開鍵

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

公開鍵の中身:

- Bitwarden の SSH キーから **公開鍵1行**をエディタで貼り付け（例: `ssh-ed25519 AAAA...`）
- 貼り付け完了まで **Phase 2 の `create-allowed_signers.sh` は実行しない**

（内容はリポジトリの `sshconfigbase` と同一。）

### 1.4 Phase 1 チェックポイント

```sh
test -f ~/.ssh/config
test -s ~/.ssh/github.com/bitwarden-github-ssh-key.pub
test -S "$HOME/.bitwarden-ssh-agent.sock"
export SSH_AUTH_SOCK="$HOME/.bitwarden-ssh-agent.sock"
ssh -T git@github.com
```

期待: GitHub からの応答（successfully authenticated または権限メッセージ）。`Permission denied` の場合は公開鍵未登録・エージェント・export を見直す。

### 1.5 clone

```sh
git clone git@github.com:onigra/dotfiles.git ~/dotfiles
```

## Phase 2 — clone 後

作業ディレクトリ: `~/dotfiles`（以降パスは `./script/...` または `~/dotfiles/...` で統一）。

### 2.1 Homebrew Bundle

```sh
brew bundle --file ~/dotfiles/homebrew/Brewfile
```

Brewfile 変更（本設計のコード変更）:

```diff
-brew "font-hack-nerd-font"
+cask "font-hack-nerd-font"
```

### 2.2 既存手順（順序・注記のみ調整）

| 順 | 手順 | 注記 |
|----|------|------|
| 1 | `./script/setup-configs.sh` | `.config/git` symlink 後 `user.email` が使える |
| 2 | Karabiner 権限 | 現状どおり |
| 3 | mise trust / install | 現状どおり |
| 4 | `chsh` zsh | 現状どおり |
| 5 | `gh auth login` | 現状どおり |
| 6 | nvim / solargraph | 現状どおり |
| 7 | `./script/create-allowed_signers.sh` | **Phase 1 で公開鍵を貼り済みであること**。失敗時は `bitwarden-github-ssh-key.pub` を確認 |
| 8 | diff-highlight symlink | 現状どおり |
| 9 | `./script/setup-tmux.sh` | 現状どおり |
| 10 | `./script/setup-iterm2.sh` | font は Brewfile cask で導入済みであること |

### 2.3 確認

```sh
cd ~/dotfiles
./script/doctor.sh
```

README 注記:

- Bitwarden を起動し、`SSH_AUTH_SOCK` が効いているシェルで実行（新しい zsh または Phase 1 と同様の export）
- Phase 1 の SSH チェックを飛ばしていた場合、ここで初めて `ssh -T` が走る

### 2.4 Cursor

現状どおり `./script/setup-cursor.sh` を別見出しで維持。

## 基礎知識セクション

「github に ssh & signing」「公開鍵のパス」は **Phase 1 の直前**に短く置く（現在の「基礎知識」を Phase 1 内に移動）。

## テスト・検証（人が行う）

本番 Mac 以外ではフル再現しない。マージ前の確認:

- [ ] README のコードブロックが上から Phase 1 → clone → Phase 2 の順になっている
- [ ] Brewfile が `cask "font-hack-nerd-font"` になっている
- [ ] ローカルで `brew bundle check --file homebrew/Brewfile` が font で落ちない（任意）

## 変更対象ファイル

| ファイル | 変更内容 |
|----------|----------|
| `README.md` | Phase 1 / Phase 2 再構成、Bitwarden export、mkdir 順、チェックポイント、brew cask 表記 |
| `homebrew/Brewfile` | `font-hack-nerd-font` を cask に |

変更しない: `script/*`（README 注記のみ）、`sshconfigbase`（内容同一のまま）、`.zshrc`（既存の Bitwarden 連携で足りる）。

## リスク

- README と `sshconfigbase` の乖離: 注記と変更時は両方更新する運用
- Phase 1 で export したシェルを閉じると SSH エージェント未設定に戻る: Phase 1 チェックポイントと doctor 注記で案内