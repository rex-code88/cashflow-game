# deploy.ps1 - One-click deploy: add + commit + push to GitHub
#
# Usage:
#   .\deploy.ps1 "what changed"      # commit with your message
#   .\deploy.ps1                     # auto message: "update yyyy-MM-dd HH:mm"
#
# Notes:
#   * Always operates on the folder this script lives in (safe to call from anywhere).
#   * If nothing changed it skips commit and still tries push (so you see "up to date").
#   * Output is plain ASCII to avoid PowerShell 5.1 codepage issues; your commit
#     message can still be Chinese / emoji / anything.

[CmdletBinding()]
param(
    [Parameter(Position = 0)]
    [string]$Message
)

$ErrorActionPreference = 'Stop'

# Force UTF-8 output so Chinese / emoji shown via Write-Host won't become mojibake on PS 5.1.
# git itself already outputs UTF-8 on Windows, so this just lines our own Write-Host up with it.
try { [Console]::OutputEncoding = [System.Text.UTF8Encoding]::new() } catch {}
$OutputEncoding = [System.Text.UTF8Encoding]::new()

# Move into the folder where this script lives, so it works no matter where you call it from.
Set-Location -Path $PSScriptRoot

function Step ($t) { Write-Host ""; Write-Host ">> $t" -ForegroundColor Cyan }
function Ok   ($t) { Write-Host "[OK] $t"            -ForegroundColor Green }
function Warn ($t) { Write-Host "[!]  $t"            -ForegroundColor Yellow }
function Bad  ($t) { Write-Host "[X]  $t"            -ForegroundColor Red }

if (-not (Test-Path .git)) {
    Bad "This folder is not a git repo. Aborting."
    exit 1
}

Step "Current branch / status"
git status -sb

# Detect changes (porcelain prints one line per changed file; empty = clean tree)
$changes = git status --porcelain

if ($changes) {
    Step "git add ."
    git add .

    if (-not $Message) {
        $Message = "update " + (Get-Date -Format 'yyyy-MM-dd HH:mm')
        Warn "No commit message given. Using default: $Message"
    }

    Step "git commit -m `"$Message`""
    git commit -m $Message
    if ($LASTEXITCODE -ne 0) { Bad "commit failed"; exit $LASTEXITCODE }
    Ok "committed"
}
else {
    Warn "Nothing changed in working tree. Skipping commit."
}

Step "git push"
git push
if ($LASTEXITCODE -ne 0) { Bad "push failed - see message above"; exit $LASTEXITCODE }

Step "Done"
git log --oneline -3
