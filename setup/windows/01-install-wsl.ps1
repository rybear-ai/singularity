# ============================================================================
# WSL2 Installation and Configuration Script
# ============================================================================
# This script sets up WSL2 on Windows with Ubuntu and configures D: drive
# Run this in PowerShell as Administrator
# ============================================================================

Write-Host "=====================================" -ForegroundColor Cyan
Write-Host "  Multi-AI Workspace Setup - Part 1  " -ForegroundColor Cyan
Write-Host "  WSL2 Installation & Configuration  " -ForegroundColor Cyan
Write-Host "=====================================" -ForegroundColor Cyan
Write-Host ""

# Check if running as Administrator
$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

if (-not $isAdmin) {
    Write-Host "ERROR: This script must be run as Administrator!" -ForegroundColor Red
    Write-Host "Please right-click PowerShell and select 'Run as Administrator'" -ForegroundColor Yellow
    pause
    exit 1
}

Write-Host "[1/8] Checking system requirements..." -ForegroundColor Green
Write-Host ""

# Check Windows version (WSL2 requires Windows 10 version 1903+ or Windows 11)
$windowsVersion = [System.Environment]::OSVersion.Version
Write-Host "Windows Version: $($windowsVersion.Major).$($windowsVersion.Minor).$($windowsVersion.Build)" -ForegroundColor Gray

if ($windowsVersion.Build -lt 18362) {
    Write-Host "ERROR: WSL2 requires Windows 10 version 1903 (build 18362) or higher" -ForegroundColor Red
    pause
    exit 1
}

# Check if virtualization is enabled
$hyperVFeature = Get-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V-All
if ($hyperVFeature.State -eq "Disabled") {
    Write-Host "WARNING: Hyper-V is disabled. WSL2 requires virtualization." -ForegroundColor Yellow
    Write-Host "Please enable virtualization in your BIOS/UEFI settings." -ForegroundColor Yellow
}

Write-Host ""
Write-Host "[2/8] Enabling WSL feature..." -ForegroundColor Green
# Enable WSL
$wslFeature = Get-WindowsOptionalFeature -Online -FeatureName Microsoft-Windows-Subsystem-Linux
if ($wslFeature.State -eq "Disabled") {
    Write-Host "Installing WSL feature..." -ForegroundColor Yellow
    dism.exe /online /enable-feature /featurename:Microsoft-Windows-Subsystem-Linux /all /norestart
} else {
    Write-Host "WSL feature already enabled ✓" -ForegroundColor Gray
}

Write-Host ""
Write-Host "[3/8] Enabling Virtual Machine Platform..." -ForegroundColor Green
# Enable Virtual Machine Platform
$vmFeature = Get-WindowsOptionalFeature -Online -FeatureName VirtualMachinePlatform
if ($vmFeature.State -eq "Disabled") {
    Write-Host "Installing Virtual Machine Platform..." -ForegroundColor Yellow
    dism.exe /online /enable-feature /featurename:VirtualMachinePlatform /all /norestart
} else {
    Write-Host "Virtual Machine Platform already enabled ✓" -ForegroundColor Gray
}

Write-Host ""
Write-Host "[4/8] Creating workspace directory structure on D: drive..." -ForegroundColor Green
Write-Host ""

# Create D: drive structure
$workspaceRoot = "D:\Development"
$directories = @(
    "$workspaceRoot",
    "$workspaceRoot\Singularity",
    "$workspaceRoot\Projects",
    "$workspaceRoot\Projects\Enterprise",
    "$workspaceRoot\Projects\Enterprise\Apps",
    "$workspaceRoot\Projects\Enterprise\Automation",
    "$workspaceRoot\Projects\Enterprise\Analytics",
    "$workspaceRoot\Projects\Creative",
    "$workspaceRoot\Projects\Creative\Content",
    "$workspaceRoot\Projects\Creative\Media",
    "$workspaceRoot\Projects\Creative\Branding",
    "$workspaceRoot\Projects\Music",
    "$workspaceRoot\Projects\Music\Productions",
    "$workspaceRoot\Projects\Music\Samples",
    "$workspaceRoot\Projects\Music\Exports",
    "$workspaceRoot\Projects\Apps",
    "$workspaceRoot\Projects\Apps\Web",
    "$workspaceRoot\Projects\Apps\Mobile",
    "$workspaceRoot\Projects\Apps\Desktop",
    "$workspaceRoot\AI-Tools",
    "$workspaceRoot\AI-Tools\mcp-server",
    "$workspaceRoot\AI-Tools\configs",
    "$workspaceRoot\AI-Tools\scripts",
    "$workspaceRoot\AI-Tools\logs",
    "$workspaceRoot\Resources",
    "$workspaceRoot\Resources\templates",
    "$workspaceRoot\Resources\templates\enterprise",
    "$workspaceRoot\Resources\templates\creative",
    "$workspaceRoot\Resources\templates\music",
    "$workspaceRoot\Resources\templates\app",
    "$workspaceRoot\Resources\assets",
    "$workspaceRoot\Resources\assets\images",
    "$workspaceRoot\Resources\assets\audio",
    "$workspaceRoot\Resources\assets\video",
    "$workspaceRoot\Resources\docs",
    "$workspaceRoot\Docker",
    "$workspaceRoot\Docker\volumes"
)

foreach ($dir in $directories) {
    if (-not (Test-Path $dir)) {
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
        Write-Host "Created: $dir" -ForegroundColor Gray
    } else {
        Write-Host "Exists:  $dir" -ForegroundColor DarkGray
    }
}

Write-Host ""
Write-Host "Directory structure created successfully! ✓" -ForegroundColor Green

Write-Host ""
Write-Host "[5/8] Creating .wslconfig file..." -ForegroundColor Green
# Create .wslconfig in user home directory for optimal performance
$wslConfigPath = "$env:USERPROFILE\.wslconfig"
$wslConfig = @"
[wsl2]
# Set memory limit (adjust based on your RAM - this is 8GB)
memory=8GB

# Set swap size
swap=4GB

# Set number of processors (adjust based on your CPU)
processors=4

# Enable localhostForwarding for accessing WSL services from Windows
localhostForwarding=true

# Set default distribution
# defaultDistribution=Ubuntu-24.04

[experimental]
# Enable sparse VHD (automatic disk space reclamation)
sparseVhd=true

# Enable mirrored networking (better network performance)
networkingMode=mirrored

# Enable DNS tunneling
dnsTunneling=true

# Auto memory reclaim
autoMemoryReclaim=gradual
"@

Set-Content -Path $wslConfigPath -Value $wslConfig
Write-Host "Created: $wslConfigPath ✓" -ForegroundColor Gray

Write-Host ""
Write-Host "[6/8] Checking for WSL kernel update..." -ForegroundColor Green
# Download and install WSL2 Linux kernel update
$kernelUpdateUrl = "https://wslstorestorage.blob.core.windows.net/wslblob/wsl_update_x64.msi"
$kernelUpdatePath = "$env:TEMP\wsl_update_x64.msi"

try {
    Write-Host "Downloading WSL2 kernel update..." -ForegroundColor Yellow
    Invoke-WebRequest -Uri $kernelUpdateUrl -OutFile $kernelUpdatePath -UseBasicParsing
    Write-Host "Installing WSL2 kernel update..." -ForegroundColor Yellow
    Start-Process -FilePath "msiexec.exe" -ArgumentList "/i `"$kernelUpdatePath`" /quiet /norestart" -Wait
    Write-Host "WSL2 kernel update installed ✓" -ForegroundColor Green
    Remove-Item $kernelUpdatePath -Force
} catch {
    Write-Host "Warning: Could not download kernel update. You may need to install it manually." -ForegroundColor Yellow
    Write-Host "Download from: https://aka.ms/wsl2kernel" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "[7/8] Setting WSL2 as default version..." -ForegroundColor Green
wsl --set-default-version 2
Write-Host "WSL2 set as default ✓" -ForegroundColor Gray

Write-Host ""
Write-Host "[8/8] Installing Ubuntu 24.04 LTS..." -ForegroundColor Green
Write-Host ""
Write-Host "Opening Microsoft Store for Ubuntu installation..." -ForegroundColor Yellow
Write-Host ""
Write-Host "IMPORTANT NEXT STEPS:" -ForegroundColor Cyan
Write-Host "1. Install 'Ubuntu 24.04 LTS' from the Microsoft Store" -ForegroundColor Yellow
Write-Host "2. Launch Ubuntu and create your username/password" -ForegroundColor Yellow
Write-Host "3. After Ubuntu first-time setup, run:" -ForegroundColor Yellow
Write-Host "   02-configure-ubuntu.ps1" -ForegroundColor White
Write-Host ""

# Open Microsoft Store to Ubuntu page
Start-Process "ms-windows-store://pdp/?ProductId=9NZ3KLHXDJP5"

Write-Host ""
Write-Host "=====================================" -ForegroundColor Cyan
Write-Host "  Phase 1 Complete!                  " -ForegroundColor Cyan
Write-Host "=====================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "A system restart is recommended to complete WSL installation." -ForegroundColor Yellow
Write-Host ""
$restart = Read-Host "Restart now? (y/n)"

if ($restart -eq 'y' -or $restart -eq 'Y') {
    Write-Host "Restarting in 10 seconds..." -ForegroundColor Yellow
    Write-Host "Press Ctrl+C to cancel" -ForegroundColor Gray
    Start-Sleep -Seconds 10
    Restart-Computer -Force
} else {
    Write-Host ""
    Write-Host "Please restart manually before proceeding to Phase 2" -ForegroundColor Yellow
    Write-Host ""
    pause
}
