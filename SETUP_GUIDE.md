# 🚀 Multi-AI Workspace Complete Setup Guide

Welcome to your comprehensive guide for setting up a professional multi-AI development workspace. This system integrates Claude, Gemini, Codex, Copilot, ElevenLabs, and Suno into a unified CLI environment optimized for enterprise, creative, and development work.

---

## 📋 Table of Contents

1. [Overview](#overview)
2. [Prerequisites](#prerequisites)
3. [Phase 1: Windows Setup (PowerShell)](#phase-1-windows-setup-powershell)
4. [Phase 2: Ubuntu Configuration](#phase-2-ubuntu-configuration)
5. [Phase 3: AI Tools Installation](#phase-3-ai-tools-installation)
6. [Phase 4: MCP Server Setup](#phase-4-mcp-server-setup)
7. [Phase 5: VSCode Integration](#phase-5-vscode-integration)
8. [Workspace Structure](#workspace-structure)
9. [Daily Workflow](#daily-workflow)
10. [Troubleshooting](#troubleshooting)

---

## 🎯 Overview

### What You're Building

A complete multi-AI workspace with:

- **WSL2 Ubuntu** running on Windows
- **Organized D: drive** structure for all projects
- **Multiple AI CLI tools** accessible from terminal
- **MCP Server** for unified AI access
- **Docker** for containerized services
- **VSCode** with full WSL integration
- **Project templates** for Enterprise, Creative, Music, and Apps

### Estimated Setup Time

- **Quick Setup**: 1-2 hours (minimal configuration)
- **Full Setup**: 3-4 hours (with all integrations and testing)

---

## ✅ Prerequisites

### Required

- **Windows 10** version 1903+ or **Windows 11**
- **At least 16GB RAM** (8GB minimum)
- **50GB free space** on D: drive
- **Administrator access** to Windows
- **Stable internet connection**

### Recommended

- **VSCode** (latest version)
- **Windows Terminal** (for better CLI experience)
- **Git for Windows** (optional but helpful)

### API Keys You'll Need

Get these API keys (you can set them up as you go):

1. **Google Gemini**: https://makersuite.google.com/app/apikey (FREE tier available)
2. **OpenAI**: https://platform.openai.com/api-keys (requires payment)
3. **Anthropic Claude**: https://console.anthropic.com/settings/keys (requires payment)
4. **ElevenLabs**: https://elevenlabs.io/app/settings/api-keys (FREE tier available)
5. **GitHub Token**: https://github.com/settings/tokens (for Copilot)

---

## 🪟 Phase 1: Windows Setup (PowerShell)

### Step 1.1: Download Setup Scripts

Open **PowerShell as Administrator** and run:

```powershell
# Navigate to your Downloads folder
cd $env:USERPROFILE\Downloads

# Clone the Singularity repository OR download the setup scripts
# If you have git:
git clone https://github.com/rybear-ai/singularity.git
cd singularity\setup\windows

# If you don't have git, download and extract the ZIP manually
```

### Step 1.2: Install WSL2

```powershell
# Run the WSL installation script
.\01-install-wsl.ps1
```

**What this does:**
- ✅ Enables WSL and Virtual Machine Platform
- ✅ Downloads WSL2 kernel update
- ✅ Creates D:\Development folder structure
- ✅ Sets up .wslconfig for optimal performance
- ✅ Opens Microsoft Store for Ubuntu installation

**After the script completes:**

1. Click "Get" in the Microsoft Store to install Ubuntu 24.04 LTS
2. Wait for installation to complete
3. Launch Ubuntu from Start Menu
4. Create your username and password when prompted
5. **Restart your computer**

### Step 1.3: Configure Ubuntu Integration

After restart, open **PowerShell as Administrator** again:

```powershell
cd $env:USERPROFILE\Downloads\singularity\setup\windows

# Run the Ubuntu configuration script
.\02-configure-ubuntu.ps1
```

**What this does:**
- ✅ Creates symbolic links in Ubuntu home directory
- ✅ Sets up environment variables
- ✅ Configures WSL to use D:\Development
- ✅ Creates workspace info display

**Important:** When prompted, choose to shutdown WSL.

### Step 1.4: Setup VSCode

```powershell
# Still in PowerShell as Administrator
.\03-setup-vscode.ps1
```

**What this does:**
- ✅ Installs essential VSCode extensions
- ✅ Creates multi-folder workspace configuration
- ✅ Sets up tasks and launch configurations
- ✅ Creates README files for each project category

**After completion:**
- Open the workspace file: `D:\Development\Multi-AI-Workspace.code-workspace`
- Install WSL extensions when prompted

---

## 🐧 Phase 2: Ubuntu Configuration

### Step 2.1: Launch Ubuntu

1. Open **Ubuntu** from Start Menu (or Windows Terminal)
2. You should see a welcome message with your workspace structure

### Step 2.2: Navigate to Singularity

```bash
# The configuration created convenient aliases
sing  # Short for: cd ~/singularity

# Or use the full path
cd ~/dev/Singularity/setup/ubuntu
```

### Step 2.3: Install Core Tools

```bash
# Make scripts executable
chmod +x *.sh

# Run the tools installation script
./01-install-tools.sh
```

**What this installs:**
- ✅ Node.js 20 LTS
- ✅ Python 3 and pip
- ✅ Docker and Docker Compose
- ✅ GitHub CLI
- ✅ Audio libraries (for ElevenLabs)
- ✅ Essential build tools

**Duration:** 10-15 minutes

**After completion:**
```bash
# Reload shell to apply changes
exec bash

# Or log out and back in for Docker permissions
exit
# Then relaunch Ubuntu
```

---

## 🤖 Phase 3: AI Tools Installation

### Step 3.1: Install AI CLIs

```bash
cd ~/singularity/setup/ubuntu

# Run the AI tools installation script
./02-install-ai-tools.sh
```

**What this installs:**
- ✅ Google Gemini CLI
- ✅ OpenAI CLI
- ✅ GitHub Copilot (gh extension)
- ✅ ElevenLabs CLI
- ✅ Suno Bark (text-to-audio)
- ✅ Claude API helper script

**Duration:** 5-10 minutes

### Step 3.2: Configure API Keys

```bash
# Copy the environment template
cp ~/ai-tools/configs/.env.template ~/ai-tools/configs/.env

# Edit with your API keys
nano ~/ai-tools/configs/.env
```

**Add your API keys:**
```bash
GOOGLE_API_KEY=your_actual_key_here
OPENAI_API_KEY=your_actual_key_here
ANTHROPIC_API_KEY=your_actual_key_here
ELEVENLABS_API_KEY=your_actual_key_here
GITHUB_TOKEN=your_actual_token_here
```

**Save:** Ctrl+O, Enter, Ctrl+X

### Step 3.3: Test AI Connections

```bash
# Test Gemini (free tier available)
~/ai-tools/scripts/test-gemini.sh

# Test OpenAI (requires API credits)
~/ai-tools/scripts/test-openai.sh

# Test ElevenLabs (free tier available)
~/ai-tools/scripts/test-elevenlabs.sh

# Authenticate GitHub CLI (for Copilot)
gh auth login
# Follow the prompts to authenticate
```

---

## 🔧 Phase 4: MCP Server Setup

The Model Context Protocol (MCP) server provides a unified interface to all your AI tools.

### Step 4.1: Install MCP Server

```bash
cd ~/singularity/setup/ubuntu

# Run the MCP server setup script
./03-setup-mcp-server.sh
```

**What this does:**
- ✅ Creates MCP server directory structure
- ✅ Installs dependencies (@modelcontextprotocol/sdk, AI SDKs)
- ✅ Sets up TypeScript configuration
- ✅ Creates starter implementation
- ✅ Copies your API keys from ai-tools config

**Duration:** 5-10 minutes

### Step 4.2: Implement Full MCP Server (Optional)

For the complete implementation with all providers:

```bash
cd ~/ai-tools/mcp-server

# Open the architecture guide
less ~/singularity/MCP_ARCHITECTURE_DESIGN.md

# The guide contains complete, production-ready code examples
# Copy sections 7.1-7.5 into the appropriate files
```

**Key files to implement:**
- `src/index.ts` - Main entry point
- `src/server.ts` - MCP server core
- `src/providers/anthropic/claude.ts` - Claude provider
- `src/providers/openai/gpt.ts` - OpenAI provider
- `src/providers/google/gemini.ts` - Gemini provider

### Step 4.3: Build and Test MCP Server

```bash
cd ~/ai-tools/mcp-server

# Install dependencies (if not done)
npm install

# Build the server
npm run build

# Start in development mode
npm run dev

# Or start in production mode
npm start
```

### Step 4.4: Docker Deployment (Alternative)

To run the MCP server and supporting services in Docker:

```bash
cd ~/dev/Singularity

# Copy environment file
cp .env.example .env
# Edit .env with your API keys
nano .env

# Start all services
docker-compose up -d

# View logs
docker-compose logs -f mcp-server

# Access services:
# - MCP Server: http://localhost:3000
# - Grafana: http://localhost:3001 (admin/admin)
# - Prometheus: http://localhost:9091
```

---

## 💻 Phase 5: VSCode Integration

### Step 5.1: Open Workspace in VSCode

1. Open VSCode
2. **File** → **Open Workspace from File**
3. Navigate to: `D:\Development\Multi-AI-Workspace.code-workspace`
4. Click "Open"

### Step 5.2: Install Recommended Extensions

VSCode will prompt you to install recommended extensions:
- ✅ Remote - WSL
- ✅ Remote - Containers
- ✅ GitHub Copilot
- ✅ Claude Code
- ✅ Docker
- ✅ GitLens
- And more...

Click "Install All" to install them.

### Step 5.3: Configure AI Tools in VSCode

#### GitHub Copilot

1. Click the Copilot icon in the status bar
2. Sign in with your GitHub account
3. Verify your Copilot subscription

#### Claude Code

1. Install Claude Desktop from https://claude.ai/download
2. Sign in to Claude Desktop
3. The VSCode extension will connect automatically

#### MCP Server Integration

Add to VSCode settings (`.vscode/settings.json`):

```json
{
  "mcp.servers": {
    "multi-ai": {
      "command": "node",
      "args": ["/mnt/d/Development/AI-Tools/mcp-server/dist/index.js"]
    }
  }
}
```

---

## 📁 Workspace Structure

Your complete workspace on D:\Development:

```
D:\Development\
│
├── Singularity\                    # Main project hub (this repository)
│   ├── setup\                      # All setup scripts
│   │   ├── windows\                # PowerShell scripts
│   │   └── ubuntu\                 # Bash scripts
│   ├── AI_CLI_INSTALLATION_GUIDE.md
│   ├── MCP_ARCHITECTURE_DESIGN.md
│   ├── SETUP_GUIDE.md              # This file
│   └── docker-compose.yml
│
├── Projects\                       # All your work projects
│   ├── Enterprise\                 # Business & automation
│   │   ├── Apps\                   # Business applications
│   │   ├── Automation\             # Workflow automation
│   │   └── Analytics\              # Data & reporting
│   │
│   ├── Creative\                   # Content creation
│   │   ├── Content\                # Writing, scripts
│   │   ├── Media\                  # Video, graphics
│   │   └── Branding\               # Design work
│   │
│   ├── Music\                      # Music production
│   │   ├── Productions\            # Project files
│   │   ├── Samples\                # Sound libraries
│   │   └── Exports\                # Final renders
│   │
│   └── Apps\                       # Software development
│       ├── Web\                    # Web apps
│       ├── Mobile\                 # Mobile apps
│       └── Desktop\                # Desktop apps
│
├── AI-Tools\                       # AI integration hub
│   ├── mcp-server\                 # MCP server
│   │   ├── src\                    # Source code
│   │   ├── dist\                   # Built code
│   │   ├── config\                 # Configuration
│   │   └── logs\                   # Log files
│   │
│   ├── configs\                    # API keys & configs
│   │   ├── .env                    # Your API keys
│   │   └── .env.template           # Template
│   │
│   └── scripts\                    # Utility scripts
│       ├── test-gemini.sh
│       ├── test-openai.sh
│       ├── test-elevenlabs.sh
│       └── claude-api.sh
│
├── Resources\                      # Shared resources
│   ├── templates\                  # Project templates
│   │   ├── enterprise\
│   │   ├── creative\
│   │   ├── music\
│   │   └── app\
│   │
│   ├── assets\                     # Shared assets
│   │   ├── images\
│   │   ├── audio\
│   │   └── video\
│   │
│   └── docs\                       # Documentation
│
└── Docker\                         # Docker configurations
    └── volumes\                    # Persistent data
```

---

## 🎯 Daily Workflow

### Starting Your Day

```bash
# Launch Ubuntu
# You'll see your workspace info

# Quick navigation
dev          # Go to D:\Development
sing         # Go to Singularity
projects     # Go to Projects
enterprise   # Go to Projects/Enterprise
creative     # Go to Projects/Creative
music        # Go to Projects/Music
apps         # Go to Projects/Apps
aitools      # Go to AI-Tools
mcp          # Go to AI-Tools/mcp-server
```

### Using AI Tools

#### Direct CLI Access

```bash
# Gemini (free tier)
gemini "Explain quantum computing"

# OpenAI
openai chat "Write a Python function for..."

# GitHub Copilot
gh copilot suggest "How do I list all Docker containers?"
gh copilot explain "docker ps -a"

# Claude API
~/ai-tools/scripts/claude-api.sh "Review this code: ..."

# ElevenLabs (text-to-speech)
elevenlabs tts "Hello world" --voice adam
```

#### Via MCP Server

```bash
# Start MCP server if not running
cd ~/ai-tools/mcp-server
npm run dev

# Or use Docker
cd ~/dev/Docker
docker-compose up -d

# Access via HTTP API at localhost:3000
curl -X POST http://localhost:3000/chat \
  -H "Content-Type: application/json" \
  -d '{"provider": "claude", "message": "Hello"}'
```

### Project Workflows

#### Enterprise Project
```bash
enterprise
mkdir new-business-app
cd new-business-app

# Initialize with your preferred stack
npm init -y
# Or: python -m venv venv

# Use AI for help
gh copilot suggest "Best practices for Flask API"
```

#### Creative Project
```bash
creative/Content
mkdir blog-post-series
cd blog-post-series

# Use AI for content generation
~/ai-tools/scripts/claude-api.sh "Write an outline for..."
```

#### Music Project
```bash
music/Productions
mkdir new-track
cd new-track

# Generate AI music ideas with Suno Bark
python3 -c "from bark import generate_audio; generate_audio('Musical idea')"
```

#### App Development
```bash
apps/Web
npx create-next-app my-app
cd my-app

# GitHub Copilot in VSCode will assist with code
code .
```

### Docker Management

```bash
# View running containers
docker ps

# View all services
docker-compose ps

# Restart MCP server
docker-compose restart mcp-server

# View logs
docker-compose logs -f

# Stop all services
docker-compose down
```

---

## 🔍 Troubleshooting

### WSL Issues

**Problem:** WSL not starting
```powershell
# In PowerShell as Admin
wsl --shutdown
wsl --unregister Ubuntu-24.04
# Reinstall Ubuntu from Microsoft Store
```

**Problem:** Can't access D: drive
```bash
# Check mounts
mount | grep /mnt/d

# If not mounted, restart WSL
# In PowerShell:
wsl --shutdown
# Then restart Ubuntu
```

### Docker Issues

**Problem:** Docker daemon not running
```bash
# Start Docker service
sudo service docker start

# Enable Docker to start on boot
sudo systemctl enable docker

# Check status
sudo service docker status
```

**Problem:** Permission denied
```bash
# Add user to docker group
sudo usermod -aG docker $USER

# Log out and back in, or:
newgrp docker
```

### Node.js / npm Issues

**Problem:** Command not found after installation
```bash
# Reload shell
exec bash

# Or add to PATH manually
export PATH=~/.npm-global/bin:$PATH
source ~/.bashrc
```

**Problem:** npm permission errors
```bash
# Use the global directory we configured
npm config set prefix '~/.npm-global'
echo 'export PATH=~/.npm-global/bin:$PATH' >> ~/.bashrc
source ~/.bashrc
```

### AI Tool Issues

**Problem:** API key not found
```bash
# Check if .env file exists and has correct keys
cat ~/ai-tools/configs/.env

# Make sure MCP server uses the same keys
cat ~/ai-tools/mcp-server/.env

# Source the environment
source ~/ai-tools/configs/.env
```

**Problem:** Rate limit errors
- Free tiers have limits (Gemini: 60/min, ElevenLabs: limited characters)
- Consider upgrading to paid tiers for production use
- Use the MCP server's rate limiting features

### MCP Server Issues

**Problem:** Build fails
```bash
cd ~/ai-tools/mcp-server

# Clean and reinstall
rm -rf node_modules package-lock.json
npm install

# Check for TypeScript errors
npx tsc --noEmit
```

**Problem:** Server won't start
```bash
# Check logs
cat ~/ai-tools/mcp-server/logs/error.log

# Check if port is already in use
lsof -i :3000

# Use a different port
export MCP_PORT=3001
npm start
```

### VSCode Issues

**Problem:** WSL extension not connecting
1. Restart VSCode
2. Run "WSL: Reopen Folder in WSL" from command palette (Ctrl+Shift+P)
3. If still failing, reinstall Remote - WSL extension

**Problem:** Copilot not working
1. Check subscription at https://github.com/settings/copilot
2. Sign out and sign in again in VSCode
3. Check output panel (View → Output → GitHub Copilot)

---

## 🎓 Next Steps

### Beginner Path

1. ✅ Complete all phases above
2. Start with simple AI queries using Gemini (free)
3. Create your first project in `Projects/Apps`
4. Use GitHub Copilot for code assistance
5. Explore the MCP server's basic features

### Intermediate Path

1. Implement the full MCP server from `MCP_ARCHITECTURE_DESIGN.md`
2. Set up Docker deployment
3. Create project templates for your specific needs
4. Integrate multiple AI providers in your workflow
5. Set up monitoring with Grafana

### Advanced Path

1. Extend the MCP server with custom providers
2. Create automated workflows combining multiple AIs
3. Set up CI/CD pipelines for your projects
4. Develop custom VSCode extensions
5. Build AI-powered tools for your specific domain

---

## 📚 Additional Resources

### Documentation

- **MCP Architecture**: `~/singularity/MCP_ARCHITECTURE_DESIGN.md`
- **AI CLI Guide**: `~/singularity/AI_CLI_INSTALLATION_GUIDE.md`
- **Project READMEs**: In each project category folder

### Official Documentation

- [WSL Documentation](https://docs.microsoft.com/en-us/windows/wsl/)
- [Docker Documentation](https://docs.docker.com/)
- [MCP Protocol](https://modelcontextprotocol.io/)
- [VSCode WSL](https://code.visualstudio.com/docs/remote/wsl)

### API Documentation

- [Anthropic Claude](https://docs.anthropic.com/)
- [OpenAI](https://platform.openai.com/docs)
- [Google Gemini](https://ai.google.dev/docs)
- [ElevenLabs](https://docs.elevenlabs.io/)
- [GitHub Copilot](https://docs.github.com/en/copilot)

---

## 🎉 You're All Set!

Your multi-AI workspace is now ready for:

- **Enterprise work**: Business apps, automation, analytics
- **Creative projects**: Content creation, media production
- **Music production**: AI-assisted composition and generation
- **App development**: Web, mobile, and desktop applications

**Start exploring and building!**

Remember:
- All your projects are organized in `D:\Development`
- Use convenient aliases for quick navigation
- Multiple AI tools are just a command away
- The MCP server unifies everything

**Happy creating!** 🚀

---

*For issues or questions, refer to the Troubleshooting section above or check the documentation in your Singularity directory.*
