# Step-by-Step Guide: Ubuntu on Windows with PowerShell 7

**Complete guide to installing Ubuntu on Windows via WSL, cloning the repo to D: drive, and setting up Gemini CLI**

**Time Required**: ~90 minutes
**Target Location**: D:\Development

---

## Prerequisites

Before you begin, ensure you have:
- **Windows 10** (version 1903+) or **Windows 11**
- **PowerShell 7** installed (check with `$PSVersionTable.PSVersion`)
- **Administrator access** to your computer
- **At least 50GB free** on your D: drive
- **Internet connection**

---

## Part 1: Install WSL2 and Ubuntu (30 minutes)

### Step 1: Open PowerShell 7 as Administrator

1. Press `Win + X`
2. Select **"Windows Terminal (Admin)"** or **"PowerShell 7 (Admin)"**
3. Confirm UAC prompt

### Step 2: Enable WSL and Virtual Machine Platform

```powershell
# Enable WSL feature
dism.exe /online /enable-feature /featurename:Microsoft-Windows-Subsystem-Linux /all /norestart

# Enable Virtual Machine Platform
dism.exe /online /enable-feature /featurename:VirtualMachinePlatform /all /norestart
```

**Expected Output**: "The operation completed successfully."

### Step 3: Restart Your Computer

```powershell
Restart-Computer
```

**Wait for restart to complete before continuing.**

---

### Step 4: Set WSL 2 as Default

Open PowerShell 7 as Admin again:

```powershell
# Set WSL 2 as default version
wsl --set-default-version 2

# Update WSL to latest version
wsl --update
```

### Step 5: Install Ubuntu 24.04

```powershell
# List available distributions
wsl --list --online

# Install Ubuntu 24.04
wsl --install -d Ubuntu-24.04
```

**This will:**
- Download Ubuntu 24.04 (~500MB)
- Install it automatically
- Launch Ubuntu for first-time setup

### Step 6: Initial Ubuntu Setup

When Ubuntu launches for the first time:

1. Wait for installation to complete (1-2 minutes)
2. **Create a username** (lowercase, no spaces)
   ```
   Enter new UNIX username: yourusername
   ```
3. **Create a password** (you won't see characters as you type)
   ```
   New password:
   Retype new password:
   ```

**Write down your username and password!**

### Step 7: Verify Installation

In PowerShell:

```powershell
# Check installed distributions
wsl --list --verbose

# Should show Ubuntu-24.04 with VERSION 2
```

---

## Part 2: Configure D: Drive and Clone Repository (15 minutes)

### Step 8: Create D:\Development Folder Structure

In **PowerShell 7 as Admin**:

```powershell
# Create main development directory on D: drive
New-Item -Path "D:\Development" -ItemType Directory -Force
New-Item -Path "D:\Development\Singularity" -ItemType Directory -Force
New-Item -Path "D:\Development\Projects" -ItemType Directory -Force
New-Item -Path "D:\Development\AI-Tools" -ItemType Directory -Force

# Verify creation
Get-ChildItem D:\Development
```

### Step 9: Clone the Singularity Repository

```powershell
# Navigate to D:\Development
cd D:\Development

# Clone your repository
git clone https://github.com/rybear-ai/singularity.git Singularity

# Navigate into the repository
cd Singularity
```

**If you don't have git installed**:
```powershell
# Install Git using winget
winget install --id Git.Git -e --source winget

# Close and reopen PowerShell, then try cloning again
```

### Step 10: Configure WSL Performance Settings

```powershell
# Create .wslconfig file in your user directory
$wslConfig = @"
[wsl2]
memory=8GB
processors=4
swap=2GB
localhostForwarding=true

[experimental]
autoMemoryReclaim=gradual
sparseVhd=true
"@

$wslConfig | Out-File -FilePath "$env:USERPROFILE\.wslconfig" -Encoding utf8

# Shutdown WSL to apply settings
wsl --shutdown
```

---

## Part 3: Link D: Drive to Ubuntu (10 minutes)

### Step 11: Launch Ubuntu

```powershell
# Start Ubuntu
wsl -d Ubuntu-24.04
```

You should now see a bash prompt like: `yourusername@COMPUTERNAME:~$`

### Step 12: Create Symbolic Links to D: Drive

In **Ubuntu terminal**:

```bash
# Navigate to home directory
cd ~

# Create symbolic link to D:\Development
ln -s /mnt/d/Development ~/dev

# Create quick access links
ln -s /mnt/d/Development/Singularity ~/singularity
ln -s /mnt/d/Development/Projects ~/projects
ln -s /mnt/d/Development/AI-Tools ~/ai-tools

# Verify links
ls -la ~ | grep "^l"
```

### Step 13: Add Helpful Aliases

```bash
# Backup original .bashrc
cp ~/.bashrc ~/.bashrc.backup

# Add aliases to .bashrc
cat >> ~/.bashrc << 'EOF'

# ===== Quick Navigation Aliases =====
alias dev='cd ~/dev'
alias sing='cd ~/singularity'
alias projects='cd ~/projects'
alias aitools='cd ~/ai-tools'

# Show workspace info on login
if [ -f ~/dev/.workspace-info ]; then
    cat ~/dev/.workspace-info
fi
EOF

# Reload .bashrc
source ~/.bashrc
```

---

## Part 4: Install Core Development Tools (20 minutes)

### Step 14: Run Automated Setup Script

Still in **Ubuntu terminal**:

```bash
# Navigate to setup directory
cd ~/singularity/setup/ubuntu

# Make scripts executable
chmod +x *.sh

# Run first setup script (installs Node.js, Docker, etc.)
./01-install-tools.sh
```

**This script installs**:
- Node.js 20 LTS
- npm and yarn
- Python 3 and pip
- Docker and Docker Compose
- GitHub CLI
- Build essentials

**Estimated time**: 15 minutes

### Step 15: Restart Shell

```bash
# Restart bash to apply changes
exec bash
```

### Step 16: Verify Installations

```bash
# Check versions
node --version    # Should show v20.x.x
npm --version     # Should show 10.x.x
docker --version  # Should show Docker version
gh --version      # Should show gh version
python3 --version # Should show Python 3.x
```

---

## Part 5: Install AI Tools Including Gemini CLI (15 minutes)

### Step 17: Run AI Tools Installation Script

```bash
# Still in ~/singularity/setup/ubuntu
./02-install-ai-tools.sh
```

**This installs**:
- ✅ **Google Gemini CLI** (`@google/genai` npm package)
- OpenAI CLI
- GitHub Copilot
- ElevenLabs CLI
- Claude API tools

**Estimated time**: 10 minutes

### Step 18: Configure API Keys

```bash
# Navigate to AI-Tools config directory
cd ~/ai-tools/configs

# Copy template
cp .env.template .env

# Edit with nano
nano .env
```

**Add your API keys** (press `Ctrl+X`, then `Y`, then `Enter` to save):

```bash
# ===== REQUIRED FOR GEMINI =====
GOOGLE_API_KEY=your-gemini-api-key-here

# ===== OPTIONAL (can add later) =====
OPENAI_API_KEY=your-openai-key
ANTHROPIC_API_KEY=your-claude-key
ELEVENLABS_API_KEY=your-elevenlabs-key
```

**Get a free Gemini API key**: https://makersuite.google.com/app/apikey

### Step 19: Test Gemini CLI

```bash
# Load environment variables
source ~/ai-tools/configs/.env

# Test Gemini
~/ai-tools/scripts/test-gemini.sh
```

**Expected output**: A response from Gemini AI!

---

## Part 6: Setup MCP Server (Optional - 15 minutes)

### Step 20: Install MCP Server

```bash
# Run MCP server setup
cd ~/singularity/setup/ubuntu
./03-setup-mcp-server.sh
```

This sets up the Multi-AI Model Context Protocol server for unified AI access.

### Step 21: Build and Start MCP Server

```bash
# Navigate to MCP server
cd ~/ai-tools/mcp-server

# Install dependencies
npm install

# Build
npm run build

# Start server
npm start
```

---

## Part 7: Setup VSCode Integration (10 minutes)

### Step 22: Install VSCode Extensions (from Windows)

In **PowerShell 7**:

```powershell
# Navigate to setup folder
cd D:\Development\Singularity\setup\windows

# Run VSCode setup script
.\03-setup-vscode.ps1
```

**This installs extensions**:
- WSL
- Remote Development
- Docker
- GitHub Copilot
- Python
- And more!

### Step 23: Open Workspace in VSCode

```powershell
# Open the multi-AI workspace
code D:\Development\Multi-AI-Workspace.code-workspace
```

---

## Quick Reference

### Essential Commands

**PowerShell 7 (Windows)**:
```powershell
wsl                          # Launch default Ubuntu
wsl -d Ubuntu-24.04          # Launch specific Ubuntu
wsl --shutdown               # Shutdown all WSL instances
wsl --list --verbose         # List all distributions
```

**Ubuntu (WSL)**:
```bash
dev                          # Go to D:\Development
sing                         # Go to Singularity repo
aitools                      # Go to AI-Tools
projects                     # Go to Projects folder

# Test AI tools
~/ai-tools/scripts/test-gemini.sh
~/ai-tools/scripts/test-openai.sh
~/ai-tools/scripts/test-claude.sh
```

### File Access

**From Windows**: Access Ubuntu files at `\\wsl$\Ubuntu-24.04\home\yourusername`

**From Ubuntu**: Access Windows files at `/mnt/c/`, `/mnt/d/`, etc.

**Your workspace**: Everything is in `D:\Development`

---

## Using Gemini CLI

### Basic Gemini Commands

```bash
# Set API key (do this once per session, or add to .bashrc)
export GOOGLE_API_KEY="your-key-here"

# Interactive Gemini chat
npx @google/generative-ai-js

# In Node.js scripts
node ~/ai-tools/scripts/test-gemini.sh
```

### Create Your Own Gemini Script

```bash
# Create a new script
nano ~/ai-tools/scripts/my-gemini-chat.js
```

Add this content:

```javascript
#!/usr/bin/env node
import { GoogleGenerativeAI } from '@google/generative-ai';

const genAI = new GoogleGenerativeAI(process.env.GOOGLE_API_KEY);

async function chat() {
  const model = genAI.getGenerativeModel({ model: 'gemini-pro' });
  const prompt = process.argv[2] || 'Hello, Gemini!';

  const result = await model.generateContent(prompt);
  console.log(result.response.text());
}

chat().catch(console.error);
```

Make it executable and run:

```bash
chmod +x ~/ai-tools/scripts/my-gemini-chat.js
~/ai-tools/scripts/my-gemini-chat.js "What is WSL?"
```

---

## Troubleshooting

### WSL Not Installing

```powershell
# Try manual installation
wsl --install

# Or install from Microsoft Store:
# Search for "Ubuntu 24.04" in Microsoft Store
```

### Git Clone Fails

```powershell
# Install git if missing
winget install --id Git.Git -e --source winget

# Configure git
git config --global user.name "Your Name"
git config --global user.email "your.email@example.com"
```

### Docker Daemon Not Starting

```bash
# Start Docker service
sudo service docker start

# Add yourself to docker group
sudo usermod -aG docker $USER

# Restart shell
exec bash
```

### Gemini API Key Not Working

```bash
# Check if key is loaded
echo $GOOGLE_API_KEY

# Reload .env file
source ~/ai-tools/configs/.env

# Test connection
curl -H "Content-Type: application/json" \
  -d '{"contents":[{"parts":[{"text":"Hello"}]}]}' \
  "https://generativelanguage.googleapis.com/v1beta/models/gemini-pro:generateContent?key=$GOOGLE_API_KEY"
```

### Permission Denied Errors

```bash
# Fix ownership of files in D:\Development
sudo chown -R $USER:$USER ~/dev
```

---

## Next Steps

### 1. Authenticate GitHub

```bash
gh auth login
# Follow the prompts to authenticate
```

### 2. Create Your First Project

```bash
# Go to apps folder
cd ~/projects/Apps

# Create a new project
npx create-next-app my-first-app

# Open in VSCode
code my-first-app
```

### 3. Explore AI Tools

```bash
# Test all AI tools
~/ai-tools/scripts/test-gemini.sh
~/ai-tools/scripts/test-openai.sh (if you have API key)
~/ai-tools/scripts/test-elevenlabs.sh (for text-to-speech)
```

### 4. Start Docker Services

```bash
cd ~/singularity
docker-compose up -d
```

---

## Cheat Sheet

### Most Used Commands

| Task | Command |
|------|---------|
| Launch Ubuntu | `wsl` (from PowerShell) |
| Go to workspace | `dev` |
| Go to Singularity | `sing` |
| Test Gemini | `~/ai-tools/scripts/test-gemini.sh` |
| Edit API keys | `nano ~/ai-tools/configs/.env` |
| Start Docker | `sudo service docker start` |
| VSCode in WSL | `code .` |
| Shutdown WSL | `wsl --shutdown` (from PowerShell) |

---

## Getting Help

- **Full Setup Guide**: See `SETUP_GUIDE.md` in repository root
- **AI Tools Reference**: See `AI_CLI_INSTALLATION_GUIDE.md`
- **MCP Architecture**: See `MCP_ARCHITECTURE_DESIGN.md`
- **GitHub Issues**: https://github.com/rybear-ai/singularity/issues

---

## Success! 🎉

You now have:
- ✅ Ubuntu 24.04 running on WSL2
- ✅ Repository cloned to D:\Development
- ✅ Gemini CLI installed and configured
- ✅ All AI tools ready to use
- ✅ VSCode integrated with WSL
- ✅ Docker and Node.js installed

**Start building with AI!** 🚀
