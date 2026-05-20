# Claude Team Setup

【こうなる】5人の専門エンジニアが、ワンコマンドであなたの PC に揃う。

【何ができるか】Claude Code を「フロントエンド・フルスタック・セキュリティ・マーケティング・データ」の5つの専門領域に分けて、それぞれ独立した設定と専用プラグインで起動できるようにする Windows 向けセットアップキット。

> 例えるなら「ひとつの会議室にコンサルを5人呼ぶ」のではなく、「5つの個室を用意して、目的別に呼び分ける」スタイル。混線せず、専門性が深まる。

---

## ━━ 想定する利用者

- Windows 11 で Claude Code を使っている方
- 非エンジニアでも利用可能（=コピペで完結する手順を用意）
- PowerShell 5.1 以上が入っていれば動作

【前提として必要なもの】

| 項目 | 確認方法 |
|---|---|
| Claude Code 本体 | `claude --version` がエラーを出さない |
| PowerShell | スタートメニューで「PowerShell」を検索して起動できる |
| Git | `git --version` がエラーを出さない |

---

## ━━ 5人のエンジニア構成

| 名前 | 役割 | 主な業務 | 搭載プラグイン |
|---|---|---|---|
| `claude-frontend` | フロントエンド開発 | UI試作・ブラウザ動作確認・外部サービス連携 | frontend-design / context7 / playwright / vercel / chrome-devtools |
| `claude-fullstack` | フルスタック開発 | サーバ・DB・フロントを横断する設計と実装 | superpowers / claude-code-setup / context7 / github / supabase / frontend-design |
| `claude-security` | セキュリティ・レビュー | 公開前のチェック・脆弱性レビュー・コミット前監査 | code-review / security-guidance / context7 / github |
| `claude-marketing` | マーケティング・営業 | 営業文面・キャンペーン企画・取引先リサーチ | brand-voice / marketing / sales / productivity |
| `claude-data` | データ分析 | 数値の見える化・CVR/CPA 分析・取引先リスト評価 | data |

---

## ━━ クイックスタート

### 【STEP 1】このリポジトリを取得

```powershell
git clone https://github.com/ykawaguchi-eng/claude-team-setup.git
cd claude-team-setup
```

### 【STEP 2】セットアップスクリプトを実行

```powershell
.\setup.ps1
```

このスクリプトは以下を自動で行います:

- 実行ポリシー（=PowerShellがスクリプトを実行できるかの設定）を必要なら緩める
- 5つの専用ディレクトリ（`~/.claude-frontend` など）を作成
- PowerShell プロファイル（=起動時に毎回読まれる設定ファイル）へ5つの関数を追記

【○】既にあるディレクトリ・関数定義は上書きしません。

### 【STEP 3】PowerShell を開き直す

タスクバーで PowerShell を右クリック → 「ウィンドウを閉じる」→ もう一度起動。

→ これで `claude-frontend` のような新しいコマンドが使えるようになります。

### 【STEP 4】marketplace（=プラグイン置き場）を追加

`marketing` と `data` のエンジニアだけ、外部マーケットプレイスの追加が必要です。
それぞれを起動して、Claude Code のプロンプトに以下を打ってください。

```text
claude-marketing
```

起動後、Claude Code 内で:

```text
/plugin marketplace add anthropics/knowledge-work-plugins
```

`claude-data` でも同じコマンドを実行します。

### 【STEP 5】プラグインを各エンジニアに入れる

各エンジニアを起動して、Claude Code 内で順番に打ち込みます。

【claude-frontend】

```text
/plugin install frontend-design@claude-plugins-official
/plugin install context7@claude-plugins-official
/plugin install playwright@claude-plugins-official
/plugin install vercel@claude-plugins-official
/plugin install chrome-devtools@claude-plugins-official
```

【claude-fullstack】

```text
/plugin install superpowers@claude-plugins-official
/plugin install claude-code-setup@claude-plugins-official
/plugin install context7@claude-plugins-official
/plugin install github@claude-plugins-official
/plugin install supabase@claude-plugins-official
/plugin install frontend-design@claude-plugins-official
```

【claude-security】

```text
/plugin install code-review@claude-plugins-official
/plugin install security-guidance@claude-plugins-official
/plugin install context7@claude-plugins-official
/plugin install github@claude-plugins-official
```

【claude-marketing】

```text
/plugin install brand-voice@knowledge-work-plugins
/plugin install marketing@knowledge-work-plugins
/plugin install sales@knowledge-work-plugins
/plugin install productivity@knowledge-work-plugins
```

【claude-data】

```text
/plugin install data@knowledge-work-plugins
```

---

## ━━ 使用例（=どんな業務で使うか）

教育サービス会社で実際に使われているシナリオを、業界に依存しない形で紹介します。

### ケース1: 取引先・パートナー候補リストの分析

【目的】新しい取引先候補のリストを評価して、優先順位をつける。

```text
claude-data
```
→ スプレッドシートを読み込んで、業界・規模・接触履歴の3軸で並び替え。

```text
claude-marketing
```
→ 上位企業向けの初回コンタクト文面をブランド・トーンに合わせて作成。

### ケース2: 取引先とのリスト交換管理サイト開発

【目的】複数の取引先と「お互いの顧客リストを交換する」業務を、Webサイト上で管理できるようにする。

```text
claude-fullstack
```
→ Supabase でログイン機能・データ管理を実装。フロントは UI 試作から着手。

```text
claude-security
```
→ コミット前に「個人情報の取り扱い・認証フロー・SQL の脆弱性」をレビュー。

### ケース3: 広告運用の CVR / CPA 改善

【目的】広告の成果が悪い原因を、データから探り出す。

```text
claude-data
```
→ クリック数・申込数・媒体別の成果を集計し、低い指標を特定。

```text
claude-marketing
```
→ 改善案（クリエイティブ案・LP 修正案）を、ブランド・ボイスに沿って提案。

### ケース4: 競合サービスの動向リサーチ

【目的】同業他社の新サービス・料金変更・キャンペーンを把握する。

```text
claude-marketing
```
→ 公開情報を収集・要約し、自社の打ち手の選択肢を整理する。

### ケース5: 受講者向けコンテンツの試作

【目的】学習サイトの新しい画面・教材ページを試作する。

```text
claude-frontend
```
→ UI を試作してブラウザで動作確認（playwright + chrome-devtools）。

```text
claude-fullstack
```
→ 試作 UI に DB と連携機能を追加して動く形にする。

---

## ━━ トラブルシューティング

### Q1. `setup.ps1` を実行したら「このシステムではスクリプトの実行が無効になっているため」というエラーが出た

【○】setup.ps1 の冒頭で自動的に実行ポリシーを変更する処理が入っていますが、それより前で止まった場合は以下を1行手動で実行してください。

```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

### Q2. PowerShell を開き直しても `claude-frontend` が「コマンドが見つかりません」と言われる

【確認1】プロファイルが読み込まれているか:

```powershell
Test-Path $PROFILE
Get-Content $PROFILE | Select-String 'claude-team-setup'
```

→ `True` と `BEGIN/END` の行が表示されれば、関数定義は入っています。

【確認2】それでも認識されない場合、プロファイルを手動で読み込み直す:

```powershell
. $PROFILE
```

### Q3. `/plugin marketplace add` で「マーケットプレイスが見つかりません」と出る

そのマーケットプレイスは Claude Code のバージョンによって名前が異なる場合があります。エラーメッセージに表示される候補名を確認してください。

### Q4. 既に `claude-frontend` などの関数を自分で定義している

setup.ps1 は `# === claude-team-setup BEGIN ===` 〜 `END` のマーカー間にのみ追記します。既存の独自定義との衝突は起きません。

ただし、両方に同名関数があると後勝ちになるため、片方を削除またはリネームしてください。

### Q5. プロファイルパスがわからない

```powershell
$PROFILE
```

→ ファイルパスが表示されます。エクスプローラーでそのパスを開けば直接編集できます。

---

## ━━ アンインストール手順

### setup.ps1 が追加した関数定義を削除する

```powershell
$content = Get-Content $PROFILE -Raw
$pattern = '(?s)# === claude-team-setup BEGIN ===.*?# === claude-team-setup END ===\s*'
($content -replace $pattern, '').TrimEnd() | Set-Content $PROFILE -Encoding UTF8
```

### 各エンジニアのディレクトリを削除する（=設定とチャット履歴も消えます）

```powershell
Remove-Item -Recurse -Force ~/.claude-frontend, ~/.claude-fullstack, ~/.claude-security, ~/.claude-marketing, ~/.claude-data
```

【▲】チャット履歴・プラグイン設定が完全に消えます。残したい場合は事前にバックアップしてください。

---

## ━━ ライセンス

MIT License — 詳細は `LICENSE` を参照。

---

## ━━ クレジット

このキットは、教育サービス企業の日常業務での試行錯誤から生まれた構成を、誰でも再現できる形に整理したものです。
