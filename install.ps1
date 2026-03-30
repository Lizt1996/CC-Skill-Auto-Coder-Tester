# install.ps1 — Install all skills from this repo
#
# Usage:
#   .\install.ps1           # Install to current project (.claude\skills\)
#   .\install.ps1 --global  # Install to global (~\.claude\skills\)

param(
    [switch]$Global
)

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$SkillsSrc = Join-Path $ScriptDir "skills"

if ($Global) {
    $Dest = Join-Path $HOME ".claude\skills"
    Write-Host "Installing skills globally to $Dest"
} else {
    $Dest = Join-Path (Get-Location) ".claude\skills"
    Write-Host "Installing skills to project: $Dest"
}

New-Item -ItemType Directory -Force -Path $Dest | Out-Null

foreach ($skillDir in Get-ChildItem -Path $SkillsSrc -Directory) {
    $target = Join-Path $Dest $skillDir.Name
    New-Item -ItemType Directory -Force -Path $target | Out-Null
    Copy-Item -Path (Join-Path $skillDir.FullName "SKILL.md") -Destination (Join-Path $target "SKILL.md") -Force
    Write-Host "  + $($skillDir.Name)"
}

Write-Host ""
Write-Host "Done. Skills installed:"
Get-ChildItem -Path $Dest -Directory | Select-Object -ExpandProperty Name
