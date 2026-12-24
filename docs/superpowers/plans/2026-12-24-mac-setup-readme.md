# Mac セットアップ README 改善 — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 新規 Mac セットアップで詰まった SSH / Bitwarden エージェント / font の問題を、README の Phase 1・Phase 2 手順と Brewfile 修正だけで防ぐ。

**Architecture:** 自動化スクリプトは追加せず、`README.md` を clone 前後の二段に再構成し、`homebrew/Brewfile` の font を Cask 宣言に直す。`sshconfigbase` は変更せず README から同一内容を参照する注記のみ付ける。

**Tech Stack:** Markdown、Homebrew Bundle、既存 `script/*.sh`（変更なし）

## Global Constraints

- 新規 `bootstrap.sh` / `preflight-ssh.sh` 等は追加しない
- `script/doctor.sh`・`script/create-allowed_signers.sh`・`.zshrc` のロジックは変更しない（README 注記のみ）
- 公開鍵は `~/.ssh/github.com/bitwarden-github-ssh-key.pub`（Bitwarden から手動貼り付け）
- Bitwarden SSH ソケット: `$HOME/.bitwarden-ssh-agent.sock`
- font パッケージは `cask "font-hack-nerd-font"`（Homebrew 上 Cask）

---

## File map

| File | Responsibility |
|------|----------------|
| `homebrew/Brewfile` | Bundle 依存宣言（font を cask に） |
| `README.md` | 新規 PC セットアップの唯一の手順書（Phase 1 → clone → Phase 2） |
| `docs/superpowers/specs/2026-12-24-mac-setup-readme-design.md` | 参照用設計（実装時に照合） |
| `sshconfigbase` | SSH config テンプレ（README と内容同一、ファイル自体は触らない） |

---

### Task 1: Brewfile の font を Cask に修正

**Files:**
- Modify: `homebrew/Brewfile:26`

**Interfaces:**
- Consumes: なし
- Produces: `brew bundle` が `font-hack-nerd-font` を Cask として解決できる Brewfile

- [ ] **Step 1: Brewfile の1行を置き換える**

`homebrew/Brewfile` の 26 行目付近を次のとおり変更する。

変更前:

```ruby
brew "font-hack-nerd-font"
```

変更後:

```ruby
cask "font-hack-nerd-font"
```

- [ ] **Step 2: Bundle の構文チェック**

Run:

```sh
cd ~/dotfiles && brew bundle check --file=homebrew/Brewfile
```

Expected: `font-hack-nerd-font` に関する「formula として見つからない」系のエラーが出ない。未インストールの他パッケージについて `brew bundle check` が非ゼロを返すことは許容（font 行が原因の失敗でないこと）。

代替確認（font 行のみ）:

```sh
brew info font-hack-nerd-font 2>&1 | head -3
```

Expected: 出力に `Cask` と表示される。

- [ ] **Step 3: Commit**

```sh
git add homebrew/Brewfile
git commit -m "$(cat <<'EOF'
fix(homebrew): font-hack-nerd-font を cask として宣言

brew bundle が Cask フォントで失敗しないようにする。
EOF
)"
```

---

### Task 2: README を Phase 1 / Phase 2 に再構成

**Files:**
- Modify: `README.md`（「新規PCでのセットアップ」セクション全体を置き換え）

**Interfaces:**
- Consumes: Task 1 の Brewfile（Phase 2 で `brew bundle` 手順は現状のままパスを維持）
- Produces: コピペ可能な Phase 1・clone・Phase 2・Cursor 見出し構成

- [ ] **Step 1: 見出し構造を次のツリーに合わせる**

```markdown
## 新規PCでのセットアップ

### Phase 1 — clone 前（GitHub に SSH で繋ぐ）
（Homebrew 最低限、Bitwarden エージェント、SSH、チェックポイント、clone）

### Phase 2 — clone 後
（brew bundle、各 script、doctor）

## Cursorのsetup
（既存の setup-cursor のみ）
```

- [ ] **Step 2: Phase 1 のコードブロックを仕様どおり書く**

Phase 1 内に、順番通りに次のブロックを置く（説明文は日本語でよい）。

**最低限パッケージ:**

```sh
brew install git
brew install --cask bitwarden
```

**Bitwarden SSH エージェント**（箇条書き + リンク https://bitwarden.com/ja-jp/help/ssh-agent/ ）:

```sh
test -S "$HOME/.bitwarden-ssh-agent.sock" && echo OK
```

```sh
export SSH_AUTH_SOCK="$HOME/.bitwarden-ssh-agent.sock"
```

注記文（そのまま近い文言でよい）:
- clone 後に `setup-configs.sh` で `.zshrc` を symlink すると、新しい zsh ではソケットがあるとき自動で `SSH_AUTH_SOCK` が設定される
- 以下の `ssh -T` は **export した同じシェル**で実行する

**基礎知識**（Phase 1 内、SSH ブロックの前）:
- GitHub の鍵は Bitwarden 管理
- 公開鍵パス: `$HOME/.ssh/github.com/bitwarden-github-ssh-key.pub`

**SSH セットアップ**（`mkdir` を `chmod` より先にすること）:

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

注記: エディタで Bitwarden の公開鍵1行を貼り付ける。`create-allowed_signers.sh` は Phase 2 まで実行しない。

注記: config の内容はリポジトリの `sshconfigbase` と同一。

**Phase 1 チェックポイント:**

```sh
test -f ~/.ssh/config
test -s ~/.ssh/github.com/bitwarden-github-ssh-key.pub
test -S "$HOME/.bitwarden-ssh-agent.sock"
export SSH_AUTH_SOCK="$HOME/.bitwarden-ssh-agent.sock"
ssh -T git@github.com
```

**clone:**

```sh
git clone git@github.com:onigra/dotfiles.git ~/dotfiles
```

- [ ] **Step 3: Phase 2 の既存手順を並べ、注記だけ追加**

Phase 2 では現行 README の順序を基本維持する:

1. `brew bundle --file ~/dotfiles/homebrew/Brewfile`
2. `./script/setup-configs.sh`（`cd ~/dotfiles` を最初に1回書いてもよい）
3. Karabiner 権限
4. mise
5. chsh
6. gh auth login
7. nvim / solargraph
8. `./script/create-allowed_signers.sh` — **注記:** Phase 1 で公開鍵を貼り済みであること。`setup-configs` 後（git config symlink 後）
9. diff-highlight
10. tmux
11. iTerm2（既存の GUI 注記を維持）

**doctor:**

```sh
cd ~/dotfiles
./script/doctor.sh
```

注記: Bitwarden 起動済み、`SSH_AUTH_SOCK` が効いているシェルで実行。

- [ ] **Step 4: 手動レビュー用チェックリスト**

- [ ] 文書内に `chmod 700 ~/.ssh` が `mkdir -p ~/.ssh` **より前**に出てこない
- [ ] `brew install git bitwarden`（formula 混在）が残っていない
- [ ] Phase 1 の最後が `git clone`、その直後が Phase 2 の `brew bundle`
- [ ] 「### sshの設定」「### リポジトリのclone」等の旧見出しが残っていないか

- [ ] **Step 5: Commit**

```sh
git add README.md
git commit -m "$(cat <<'EOF'
docs(readme): 新規 Mac セットアップを Phase 1/2 に再構成

SSH・Bitwarden エージェント・公開鍵の順序とチェックポイントを明示する。
EOF
)"
```

---

### Task 3: 設計との突合（最終確認）

**Files:**
- Read: `docs/superpowers/specs/2026-12-24-mac-setup-readme-design.md`
- Read: `README.md`, `homebrew/Brewfile`

- [ ] **Step 1: 設計の「変更対象ファイル」がすべて反映されている**

| 設計の要件 | 確認 |
|------------|------|
| Brewfile cask | Task 1 |
| Phase 1 Bitwarden export | README |
| mkdir 順 | README |
| touch + 公開鍵貼付 | README |
| create-allowed_signers 前提 | README Phase 2 |
| doctor 注記 | README |
| script 無変更 | git diff に `script/` が含まれない |

- [ ] **Step 2: 任意 — diff のみ確認**

```sh
git diff origin/master -- README.md homebrew/Brewfile
```

Expected: 上記2ファイルのみ（他はユーザーの未コミット変更と混ざらないよう注意）。

---

## Plan self-review（実施記録）

- **Spec coverage:** Phase 1/2、Brewfile、非ゴール（スクリプト不変更）→ Task 1–3 でカバー
- **Placeholder scan:** なし
- **Type consistency:** N/A（コード API なし）