# Haliso Claude Config Installer — Windows (PowerShell)
# Run with: powershell -ExecutionPolicy Bypass -File install.ps1

$ErrorActionPreference = "Stop"

$ClaudeDir  = "$env:USERPROFILE\.claude"
$SkillsSrc  = Join-Path $PSScriptRoot "skills"
$SkillsDest = Join-Path $ClaudeDir "skills"

Write-Host "Installing Claude skills to $SkillsDest ..." -ForegroundColor Cyan

# Create destination if needed
if (-not (Test-Path $SkillsDest)) {
    New-Item -ItemType Directory -Path $SkillsDest -Force | Out-Null
}

# Copy each skill folder
Get-ChildItem -Path $SkillsSrc -Directory | ForEach-Object {
    $skillName = $_.Name
    $dest = Join-Path $SkillsDest $skillName

    if (Test-Path $dest) {
        Write-Host "  [UPDATE] $skillName" -ForegroundColor Yellow
        Remove-Item $dest -Recurse -Force
    } else {
        Write-Host "  [NEW]    $skillName" -ForegroundColor Green
    }

    Copy-Item $_.FullName $dest -Recurse
}

# Bootstrap settings.json if it doesn't exist yet
$settings = Join-Path $ClaudeDir "settings.json"
$template  = Join-Path $PSScriptRoot "settings.template.json"
if (-not (Test-Path $settings) -and (Test-Path $template)) {
    Write-Host "  [NEW]    settings.json (from template)" -ForegroundColor Green
    Copy-Item $template $settings
}

$count = (Get-ChildItem $SkillsDest -Directory).Count
Write-Host ""
Write-Host "Done! $count skills installed." -ForegroundColor Green
Write-Host "Restart Claude Code to pick up the changes." -ForegroundColor Cyan
