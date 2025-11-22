# Multi-AI Workspace Setup Scripts

This directory contains all the scripts needed to set up your complete multi-AI development workspace.

## 📁 Directory Structure

```
setup/
├── windows/              # PowerShell scripts (run first)
│   ├── 01-install-wsl.ps1
│   ├── 02-configure-ubuntu.ps1
│   └── 03-setup-vscode.ps1
│
└── ubuntu/               # Bash scripts (run after Windows setup)
    ├── 01-install-tools.sh
    ├── 02-install-ai-tools.sh
    └── 03-setup-mcp-server.sh
```

## 🚀 Quick Start

### Windows (PowerShell as Administrator)

```powershell
# 1. Install WSL2
.\windows\01-install-wsl.ps1

# Install Ubuntu from Microsoft Store, then restart

# 2. Configure Ubuntu integration
.\windows\02-configure-ubuntu.ps1

# 3. Setup VSCode
.\windows\03-setup-vscode.ps1
```

### Ubuntu (After Windows setup)

```bash
# 1. Install core tools
cd ~/singularity/setup/ubuntu
chmod +x *.sh
./01-install-tools.sh

# Restart shell: exec bash

# 2. Install AI tools
./02-install-ai-tools.sh

# Configure API keys:
cp ~/ai-tools/configs/.env.template ~/ai-tools/configs/.env
nano ~/ai-tools/configs/.env

# 3. Setup MCP server
./03-setup-mcp-server.sh
```

## 📖 Full Documentation

See **[SETUP_GUIDE.md](../SETUP_GUIDE.md)** in the root directory for complete step-by-step instructions.

## ⚡ What Gets Installed

### Windows Phase
- WSL2 with Ubuntu 24.04
- Optimized WSL configuration
- D:\Development directory structure
- VSCode with all extensions
- Project templates

### Ubuntu Phase
- Node.js 20 LTS
- Python 3 + pip
- Docker + Docker Compose
- GitHub CLI
- Audio libraries

### AI Tools Phase
- Google Gemini CLI
- OpenAI CLI
- GitHub Copilot (gh extension)
- ElevenLabs CLI
- Suno Bark
- Claude API helper

### MCP Server Phase
- Model Context Protocol server
- Multi-AI provider integration
- TypeScript build system
- Docker deployment configs

## 🎯 Result

A complete workspace at `D:\Development` with:

```
D:\Development\
├── Singularity/        # This repo + setup scripts
├── Projects/           # Your work (Enterprise, Creative, Music, Apps)
├── AI-Tools/           # All AI configurations
├── Resources/          # Templates and assets
└── Docker/             # Container configs
```

## 🔧 Individual Script Details

### Windows Scripts

#### 01-install-wsl.ps1
- Enables WSL and VM Platform features
- Downloads WSL2 kernel update
- Creates D:\Development folder structure
- Configures .wslconfig for performance
- Opens Microsoft Store for Ubuntu

#### 02-configure-ubuntu.ps1
- Creates WSL configuration
- Sets up symbolic links (~/dev, ~/singularity, etc.)
- Adds environment variables and aliases
- Creates workspace info display

#### 03-setup-vscode.ps1
- Installs VSCode extensions (Copilot, Docker, WSL, etc.)
- Creates multi-folder workspace
- Sets up tasks and launch configs
- Creates README files for project categories

### Ubuntu Scripts

#### 01-install-tools.sh
- Updates system packages
- Installs build essentials
- Installs Node.js 20 from NodeSource
- Installs Python 3 and pip
- Installs Docker Engine
- Installs GitHub CLI
- Configures npm global directory

#### 02-install-ai-tools.sh
- Installs Gemini CLI (npm)
- Installs OpenAI CLI (npm)
- Installs Copilot via gh extension
- Installs ElevenLabs CLI (npm)
- Installs Suno Bark (pip)
- Creates Claude API helper script
- Sets up .env template and test scripts

#### 03-setup-mcp-server.sh
- Creates MCP server directory structure
- Copies architecture files from Singularity
- Installs TypeScript and dependencies
- Sets up build configuration
- Creates starter implementation
- Configures environment variables

## ⚙️ Configuration Files Created

### Windows
- `%USERPROFILE%\.wslconfig` - WSL2 performance settings
- `D:\Development\Multi-AI-Workspace.code-workspace` - VSCode workspace
- `D:\Development\.workspace-info` - Welcome message

### Ubuntu
- `~/.bashrc` - Environment variables and aliases
- `/etc/wsl.conf` - WSL distribution settings
- `~/ai-tools/configs/.env` - API keys
- `~/ai-tools/mcp-server/.env` - MCP server config

## 🎓 Prerequisites

- Windows 10 (1903+) or Windows 11
- At least 16GB RAM (8GB minimum)
- 50GB free space on D: drive
- Administrator access
- Internet connection

## 📝 Notes

- Scripts are idempotent (safe to run multiple times)
- All scripts include error checking
- Progress is shown with color-coded output
- Each script explains what it does before running

## 🆘 Troubleshooting

If any script fails:

1. Read the error message carefully
2. Check [SETUP_GUIDE.md](../SETUP_GUIDE.md) troubleshooting section
3. Ensure you have administrator/sudo privileges
4. Verify internet connection
5. Try running the script again (they're safe to re-run)

## 🔐 Security

- Never commit .env files (they're in .gitignore)
- Keep API keys secure
- Use environment variables, not hardcoded keys
- Review scripts before running with admin privileges

## 📚 Additional Resources

- [SETUP_GUIDE.md](../SETUP_GUIDE.md) - Complete setup guide
- [MCP_ARCHITECTURE_DESIGN.md](../MCP_ARCHITECTURE_DESIGN.md) - MCP server details
- [AI_CLI_INSTALLATION_GUIDE.md](../AI_CLI_INSTALLATION_GUIDE.md) - AI tools reference

---

**Ready to start?** Open [SETUP_GUIDE.md](../SETUP_GUIDE.md) and follow Phase 1!
