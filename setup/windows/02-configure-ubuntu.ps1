# ============================================================================
# Ubuntu Configuration Script (Run from Windows PowerShell)
# ============================================================================
# This script configures Ubuntu to use D:\Development as its workspace
# Run this AFTER Ubuntu is installed and you've completed first-time setup
# ============================================================================

Write-Host "=====================================" -ForegroundColor Cyan
Write-Host "  Multi-AI Workspace Setup - Part 2  " -ForegroundColor Cyan
Write-Host "  Ubuntu WSL Configuration           " -ForegroundColor Cyan
Write-Host "=====================================" -ForegroundColor Cyan
Write-Host ""

# Check if WSL is installed
$wslCheck = wsl --list --quiet 2>&1
if ($LASTEXITCODE -ne 0) {
    Write-Host "ERROR: WSL is not installed or not configured properly" -ForegroundColor Red
    Write-Host "Please run 01-install-wsl.ps1 first" -ForegroundColor Yellow
    pause
    exit 1
}

# List WSL distributions
Write-Host "[1/6] Checking WSL distributions..." -ForegroundColor Green
Write-Host ""
wsl --list --verbose
Write-Host ""

# Verify Ubuntu is installed
$ubuntuInstalled = wsl --list --quiet | Select-String -Pattern "Ubuntu"
if (-not $ubuntuInstalled) {
    Write-Host "ERROR: Ubuntu is not installed" -ForegroundColor Red
    Write-Host "Please install Ubuntu from Microsoft Store first" -ForegroundColor Yellow
    Write-Host "Link: https://www.microsoft.com/store/productId/9NZ3KLHXDJP5" -ForegroundColor Yellow
    pause
    exit 1
}

Write-Host "[2/6] Setting up workspace paths..." -ForegroundColor Green
Write-Host ""

$workspaceRoot = "D:\Development"
$singularityPath = "$workspaceRoot\Singularity"

# Create wsl.conf content
$wslConfContent = @"
[boot]
systemd=true

[automount]
enabled=true
root=/mnt
options=metadata,umask=22,fmask=11

[network]
generateHosts=true
generateResolvConf=true

[interop]
enabled=true
appendWindowsPath=true
"@

Write-Host "Creating WSL configuration in Ubuntu..." -ForegroundColor Yellow

# Write wsl.conf to Ubuntu (requires sudo)
$wslConfContent | wsl bash -c "sudo tee /etc/wsl.conf > /dev/null"
Write-Host "WSL configuration created ✓" -ForegroundColor Gray

Write-Host ""
Write-Host "[3/6] Creating symbolic links in Ubuntu home directory..." -ForegroundColor Green
Write-Host ""

# Create symlinks in Ubuntu home directory
wsl bash -c @"
# Create convenient symlinks
ln -sf /mnt/d/Development ~/dev
ln -sf /mnt/d/Development/Singularity ~/singularity
ln -sf /mnt/d/Development/Projects ~/projects
ln -sf /mnt/d/Development/AI-Tools ~/ai-tools
ln -sf /mnt/d/Development/Resources ~/resources

echo 'Symbolic links created:'
ls -la ~ | grep '^l'
"@

Write-Host ""
Write-Host "[4/6] Setting up Ubuntu environment variables..." -ForegroundColor Green
Write-Host ""

# Create .profile additions
$profileAdditions = @"

# ============================================================================
# Multi-AI Workspace Environment Variables
# ============================================================================

# Workspace paths
export WORKSPACE_ROOT="/mnt/d/Development"
export SINGULARITY_HOME="\$WORKSPACE_ROOT/Singularity"
export PROJECTS_HOME="\$WORKSPACE_ROOT/Projects"
export AI_TOOLS_HOME="\$WORKSPACE_ROOT/AI-Tools"
export RESOURCES_HOME="\$WORKSPACE_ROOT/Resources"

# Set default working directory to dev
if [ "\$(pwd)" = "\$HOME" ]; then
    cd ~/dev 2>/dev/null || true
fi

# AI Tools paths
export PATH="\$AI_TOOLS_HOME/scripts:\$PATH"

# MCP Server configuration
export MCP_SERVER_HOME="\$AI_TOOLS_HOME/mcp-server"
export MCP_LOGS_DIR="\$AI_TOOLS_HOME/logs"

# Node.js configuration (for AI tools)
export NODE_OPTIONS="--max-old-space-size=4096"

# Aliases for quick navigation
alias dev='cd ~/dev'
alias projects='cd ~/projects'
alias enterprise='cd ~/projects/Enterprise'
alias creative='cd ~/projects/Creative'
alias music='cd ~/projects/Music'
alias apps='cd ~/projects/Apps'
alias aitools='cd ~/ai-tools'
alias mcp='cd ~/ai-tools/mcp-server'
alias sing='cd ~/singularity'

# Docker aliases
alias dc='docker-compose'
alias dps='docker ps'
alias dlog='docker-compose logs -f'

# Git aliases for better workflow
alias gs='git status'
alias ga='git add'
alias gc='git commit'
alias gp='git push'
alias gl='git log --oneline --graph --decorate'

# ============================================================================
# Display workspace info on login
# ============================================================================
if [ -f "\$WORKSPACE_ROOT/.workspace-info" ]; then
    cat "\$WORKSPACE_ROOT/.workspace-info"
fi
"@

# Append to .bashrc (or .profile if .bashrc doesn't exist)
$profileAdditions | wsl bash -c "cat >> ~/.bashrc"
Write-Host "Environment variables configured ✓" -ForegroundColor Gray

Write-Host ""
Write-Host "[5/6] Creating workspace info file..." -ForegroundColor Green

# Create workspace info file
$workspaceInfo = @"
╔════════════════════════════════════════════════════════════════╗
║           🚀 Multi-AI Workspace Environment                    ║
╚════════════════════════════════════════════════════════════════╝

📁 Workspace Structure:
   • ~/dev              → D:\Development
   • ~/singularity      → Main project hub (this repo)
   • ~/projects         → All your projects
   • ~/ai-tools         → AI tool configurations
   • ~/resources        → Templates & assets

🎯 Quick Navigation:
   dev, projects, enterprise, creative, music, apps, aitools, mcp

📊 Project Categories:
   Enterprise  → Business apps & automation
   Creative    → Content creation projects
   Music       → Music production
   Apps        → Web, Mobile, Desktop apps

🤖 AI Tools:
   Claude, Gemini, Codex, Copilot, ElevenLabs, Suno
   MCP Server → Unified AI interface

📚 Next Steps:
   1. Run: cd ~/singularity
   2. Run: ./setup/ubuntu/01-install-tools.sh
   3. Configure API keys in ~/ai-tools/configs

════════════════════════════════════════════════════════════════
"@

Set-Content -Path "$workspaceRoot\.workspace-info" -Value $workspaceInfo
Write-Host "Workspace info created ✓" -ForegroundColor Gray

Write-Host ""
Write-Host "[6/6] Copying setup scripts to Singularity directory..." -ForegroundColor Green
Write-Host ""

# Copy this repository's setup scripts to Singularity directory if not already there
$currentScriptPath = $PSScriptRoot
if ($currentScriptPath -and (Test-Path $currentScriptPath)) {
    $targetPath = "$singularityPath\setup"
    if (-not (Test-Path $targetPath)) {
        Copy-Item -Path $currentScriptPath\..\ -Destination $singularityPath -Recurse -Force
        Write-Host "Setup scripts copied to Singularity directory ✓" -ForegroundColor Gray
    } else {
        Write-Host "Setup scripts already in Singularity directory ✓" -ForegroundColor Gray
    }
}

Write-Host ""
Write-Host "=====================================" -ForegroundColor Cyan
Write-Host "  Phase 2 Complete!                  " -ForegroundColor Cyan
Write-Host "=====================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Ubuntu configuration complete! ✓" -ForegroundColor Green
Write-Host ""
Write-Host "WSL needs to be restarted to apply changes." -ForegroundColor Yellow
Write-Host ""
Write-Host "NEXT STEPS:" -ForegroundColor Cyan
Write-Host "1. Close all WSL terminals" -ForegroundColor White
Write-Host "2. Run in PowerShell:" -ForegroundColor White
Write-Host "   wsl --shutdown" -ForegroundColor Yellow
Write-Host "3. Launch Ubuntu again" -ForegroundColor White
Write-Host "4. Run the Ubuntu setup script:" -ForegroundColor White
Write-Host "   cd ~/singularity/setup/ubuntu" -ForegroundColor Yellow
Write-Host "   chmod +x *.sh" -ForegroundColor Yellow
Write-Host "   ./01-install-tools.sh" -ForegroundColor Yellow
Write-Host ""

$shutdown = Read-Host "Shutdown WSL now? (y/n)"

if ($shutdown -eq 'y' -or $shutdown -eq 'Y') {
    Write-Host ""
    Write-Host "Shutting down WSL..." -ForegroundColor Yellow
    wsl --shutdown
    Write-Host ""
    Write-Host "WSL shut down successfully!" -ForegroundColor Green
    Write-Host "You can now launch Ubuntu and continue with Phase 3" -ForegroundColor Yellow
    Write-Host ""
} else {
    Write-Host ""
    Write-Host "Remember to run 'wsl --shutdown' before continuing!" -ForegroundColor Yellow
    Write-Host ""
}

pause
