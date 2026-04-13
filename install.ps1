$ErrorActionPreference = "Stop"

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
Write-Host "Installing .config from: $ScriptDir"

# --- Claude Code ---
# Set CLAUDE_CONFIG_DIR so Claude Code uses ~/.config/claude/
Write-Host ""
Write-Host "Configuring Claude Code..."

$ConfigDir = Join-Path $env:USERPROFILE ".config\claude"
$CurrentValue = [System.Environment]::GetEnvironmentVariable("CLAUDE_CONFIG_DIR", "User")

if ($CurrentValue -eq $ConfigDir) {
    Write-Host "  CLAUDE_CONFIG_DIR already set to $ConfigDir"
} else {
    [System.Environment]::SetEnvironmentVariable("CLAUDE_CONFIG_DIR", $ConfigDir, "User")
    $env:CLAUDE_CONFIG_DIR = $ConfigDir
    Write-Host "  Set CLAUDE_CONFIG_DIR=$ConfigDir (user environment variable)"
}

# Migrate existing ~/.claude if present
$OldDir = Join-Path $env:USERPROFILE ".claude"
$SettingsFile = Join-Path $ConfigDir "settings.json"

if ((Test-Path $OldDir) -and -not (Test-Path $SettingsFile)) {
    Write-Host "  Migrating existing $OldDir to $ConfigDir ..."
    Copy-Item -Path "$OldDir\*" -Destination $ConfigDir -Recurse -Force
    Write-Host "  Migration complete. You can remove $OldDir once verified."
} elseif (Test-Path $OldDir) {
    Write-Host "  Note: Both $OldDir and $ConfigDir exist. Skipping migration."
}

# --- Add future software setup below ---

Write-Host ""
Write-Host "Done. Restart your terminal for changes to take effect."
