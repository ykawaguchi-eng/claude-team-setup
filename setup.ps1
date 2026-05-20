#Requires -Version 5.1
<#
.SYNOPSIS
  Claude Code 5人専門エンジニアのワンコマンドセットアップ
.DESCRIPTION
  engineers.json を読み込み、各エンジニアのディレクトリと
  PowerShell プロファイル関数を作成する。
  プラグインの導入は Claude Code 起動中に手動で行う前提。
#>

[CmdletBinding()]
param(
    [string]$EngineersJsonPath
)

$ErrorActionPreference = 'Stop'
$scriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
if (-not $EngineersJsonPath) {
    $EngineersJsonPath = Join-Path $scriptRoot 'engineers.json'
}

$MarkerBegin = '# === claude-team-setup BEGIN ==='
$MarkerEnd   = '# === claude-team-setup END ==='

function Write-Section($title) {
    Write-Host ''
    Write-Host ('=' * 50) -ForegroundColor Cyan
    Write-Host "[*] $title" -ForegroundColor Cyan
    Write-Host ('=' * 50) -ForegroundColor Cyan
}

function Write-Ok($msg)    { Write-Host "  [OK]   $msg" -ForegroundColor Green }
function Write-Skip($msg)  { Write-Host "  [SKIP] $msg" -ForegroundColor DarkGray }
function Write-Warn2($msg) { Write-Host "  [!]    $msg" -ForegroundColor Yellow }

# ----- 1. 実行ポリシー確認 -----
Write-Section '実行ポリシー（=スクリプトの実行可否設定）の確認'
$currentPolicy = Get-ExecutionPolicy -Scope CurrentUser
if ($currentPolicy -eq 'Restricted') {
    Write-Warn2 "現在 Restricted のため RemoteSigned に変更します"
    Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser -Force
    Write-Ok '変更しました（CurrentUser スコープ）'
} else {
    Write-Skip "現在 $currentPolicy のため変更不要"
}

# ----- 2. engineers.json 読み込み -----
Write-Section 'engineers.json の読み込み'
if (-not (Test-Path $EngineersJsonPath)) {
    Write-Error "engineers.json が見つかりません: $EngineersJsonPath"
    exit 1
}
try {
    $data = Get-Content $EngineersJsonPath -Raw -Encoding UTF8 | ConvertFrom-Json
} catch {
    Write-Error "engineers.json の読み込みに失敗しました: $_"
    exit 1
}
Write-Ok "$($data.engineers.Count) 人のエンジニア定義を読み込みました"

# ----- 3. ディレクトリ作成 -----
Write-Section '各エンジニア用ディレクトリの作成'
foreach ($eng in $data.engineers) {
    $dir = Join-Path $env:USERPROFILE ".$($eng.name)"
    if (Test-Path $dir) {
        Write-Skip "$($eng.name)  → 既にあります（=設定を保持）"
    } else {
        New-Item -ItemType Directory -Path $dir | Out-Null
        Write-Ok "$($eng.name)  → 作成しました"
    }
}

# ----- 4. PowerShell プロファイル更新 -----
Write-Section 'PowerShell プロファイルへ関数定義を追記'
$profilePath = $PROFILE
$profileDir  = Split-Path -Parent $profilePath
if (-not (Test-Path $profileDir)) {
    New-Item -ItemType Directory -Path $profileDir -Force | Out-Null
    Write-Ok "プロファイル用ディレクトリを作成: $profileDir"
}
if (-not (Test-Path $profilePath)) {
    New-Item -ItemType File -Path $profilePath -Force | Out-Null
    Write-Ok "プロファイルを新規作成: $profilePath"
}

$existing = Get-Content $profilePath -Raw -ErrorAction SilentlyContinue
if ($existing -and $existing.Contains($MarkerBegin)) {
    Write-Skip 'マーカーブロックが既にあります（=スキップ）'
} else {
    $block = @()
    $block += ''
    $block += $MarkerBegin
    $block += '# このブロックは setup.ps1 によって自動生成されています。'
    $block += '# アンインストールするときは BEGIN〜END 行ごと削除してください。'
    foreach ($eng in $data.engineers) {
        $name = $eng.name
        $dir  = ".$name"
        $block += ''
        $block += "function $name {"
        $block += "    `$env:CLAUDE_CONFIG_DIR = `"`$env:USERPROFILE\$dir`""
        $block += '    claude @args'
        $block += '}'
    }
    $block += ''
    $block += $MarkerEnd
    $block += ''
    Add-Content -Path $profilePath -Value ($block -join [System.Environment]::NewLine) -Encoding UTF8
    Write-Ok "$($data.engineers.Count) 個の関数定義を追記しました"
}

# ----- 5. 完了案内 -----
Write-Section 'セットアップ完了 → 次にやること'
Write-Host ''
Write-Host '[1] PowerShell を一度閉じて開き直してください' -ForegroundColor White
Write-Host '    -> 新しい関数（claude-frontend など）が認識されます'
Write-Host ''
Write-Host '[2] marketplace（=プラグイン置き場）の追加が必要なエンジニアを起動して登録' -ForegroundColor White
foreach ($mp in $data.marketplaces) {
    if ($mp.addCommand) {
        Write-Host "    [*] $($mp.id) を必要とするエンジニアで以下を実行:" -ForegroundColor White
        Write-Host "        $($mp.addCommand)" -ForegroundColor Yellow
    }
}
Write-Host ''
Write-Host '[3] 各エンジニアを起動してプラグインをインストール' -ForegroundColor White
foreach ($eng in $data.engineers) {
    Write-Host ''
    Write-Host "    [o] $($eng.name)  （= $($eng.role)）" -ForegroundColor White
    Write-Host "        起動: $($eng.name)" -ForegroundColor Yellow
    foreach ($p in $eng.plugins) {
        Write-Host "        /plugin install $($p.id)@$($p.marketplace)" -ForegroundColor Yellow
    }
}
Write-Host ''
Write-Host '詳しい使い方は README.md を参照してください。' -ForegroundColor Cyan
Write-Host ''
