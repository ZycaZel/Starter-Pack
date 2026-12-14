# Claude Starter Kit for Windows PowerShell (5.1 and 7+).
#   .\install.ps1                      # core + dev (recommended)
#   .\install.ps1 -All                 # core + dev + builder + lab
#   .\install.ps1 -Packs core,builder  # pick packs: core, dev, builder, lab
#   .\install.ps1 -DryRun              # print what would happen, change nothing
# If scripts are blocked:  powershell -ExecutionPolicy Bypass -File .\install.ps1
param(
  [string[]]$Packs = @('core','dev'),
  [switch]$All,
  [switch]$DryRun
)
$ErrorActionPreference = 'Continue'
if ($All) { $Packs = @('core','dev','builder','lab') }
# 'powershell -File' hands "builder,lab" over as one string, so split on commas and spaces ourselves.
$Packs = @($Packs | ForEach-Object { $_ -split '[,\s]+' } | Where-Object { $_ } | ForEach-Object { $_.ToLower() })
$bad = @($Packs | Where-Object { @('core','dev','builder','lab') -notcontains $_ })
if ($bad.Count) { Write-Host "Unknown pack: $($bad -join ', '). Choose from: core, dev, builder, lab" -ForegroundColor Red; exit 1 }

$KitDir = $PSScriptRoot
$LabDir = if ($env:CLAUDE_LAB_DIR) { $env:CLAUDE_LAB_DIR } else { Join-Path $HOME 'claude-lab' }
$ClaudeDir = if ($env:CLAUDE_CONFIG_DIR) { $env:CLAUDE_CONFIG_DIR } else { Join-Path $HOME '.claude' }
$script:ok = 0
$script:failed = @()

function Run([string]$exe, [string[]]$argv) {
  Write-Host "  > $exe $($argv -join ' ')" -ForegroundColor DarkGray
  if ($DryRun) { return $true }
  & $exe @argv *> $null
  return ($LASTEXITCODE -eq 0)
}
function Plugin([string]$id) {
  if (Run 'claude' @('plugin','install',$id)) { Write-Host "  [ok] $id" -ForegroundColor Green; $script:ok++ }
  else { Write-Host "  [failed] $id" -ForegroundColor Red; $script:failed += $id }
}

Write-Host "Claude Starter Kit: packs = $($Packs -join ', ')"
if (-not (Get-Command git -ErrorAction SilentlyContinue)) { Write-Host 'git is required: https://git-scm.com/download/win' -ForegroundColor Red; exit 1 }
if (-not (Get-Command claude -ErrorAction SilentlyContinue)) {
  Write-Host 'Claude Code is not installed. Install it first, then open a new PowerShell window:' -ForegroundColor Yellow
  Write-Host '  irm https://claude.ai/install.ps1 | iex'
  exit 1
}

Write-Host "`n== Marketplaces"
$null = Run 'claude' @('plugin','marketplace','add','anthropics/skills')       # anthropic-agent-skills
$null = Run 'claude' @('plugin','marketplace','add','anthropics/claude-code')  # claude-code-plugins
$null = Run 'claude' @('plugin','marketplace','update')

if ($Packs -contains 'core') {
  Write-Host "`n== core: Word/PDF/PowerPoint/Excel skills + skill authoring"
  Plugin 'document-skills@anthropic-agent-skills'
  Plugin 'example-skills@anthropic-agent-skills'
}
if ($Packs -contains 'dev') {
  Write-Host "`n== dev: Anthropic's Claude Code workflow plugins"
  foreach ($p in 'code-review','commit-commands','feature-dev','pr-review-toolkit','security-guidance','hookify') { Plugin "$p@claude-code-plugins" }
}
if ($Packs -contains 'builder') {
  Write-Host "`n== builder: for building on the Claude API / Agent SDK"
  Plugin 'claude-api@anthropic-agent-skills'
  Plugin 'agent-sdk-dev@claude-code-plugins'
  Plugin 'plugin-dev@claude-code-plugins'
}
if ($Packs -contains 'lab') {
  Write-Host "`n== lab: cloning the learning repos to $LabDir"
  if (-not $DryRun) { New-Item -ItemType Directory -Force -Path $LabDir | Out-Null }
  foreach ($r in 'anthropic-cookbook','claude-quickstarts','courses') {
    $dest = Join-Path $LabDir $r
    if (Test-Path (Join-Path $dest '.git')) { $null = Run 'git' @('-C',$dest,'pull','-q','--ff-only') }
    elseif (Run 'git' @('clone','-q','--depth','1',"https://github.com/anthropics/$r.git",$dest)) { Write-Host "  [ok] $r" -ForegroundColor Green }
    else { Write-Host "  [failed] $r" -ForegroundColor Red; $script:failed += $r }
  }
  $labMd = Join-Path $LabDir 'CLAUDE.md'
  if (-not (Test-Path $labMd) -and -not $DryRun) { Copy-Item (Join-Path (Join-Path $KitDir 'templates') 'lab-CLAUDE.md') $labMd }
  Write-Host "  open it with:  cd `"$LabDir`"; claude"
}

Write-Host "`n== Global instructions"
$globalMd = Join-Path $ClaudeDir 'CLAUDE.md'
if (Test-Path $globalMd) {
  Write-Host "  $globalMd already exists, left untouched (see templates\CLAUDE.md to merge by hand)"
} elseif (-not $DryRun) {
  New-Item -ItemType Directory -Force -Path $ClaudeDir | Out-Null
  Copy-Item (Join-Path (Join-Path $KitDir 'templates') 'CLAUDE.md') $globalMd
  Write-Host "  [ok] installed $globalMd" -ForegroundColor Green
}

$msg = "`nDone: $($script:ok) plugins installed"
if ($script:failed.Count) { $msg += ", failed: $($script:failed -join ', ')" }
Write-Host "$msg."
Write-Host 'Restart Claude Code, then run /plugin to see them. Try: "use the pdf skill to ..." or /code-review'
if ($script:failed.Count) { exit 1 }
