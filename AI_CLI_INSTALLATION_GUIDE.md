# AI CLI Tools Installation Guide for WSL/Ubuntu

Comprehensive installation and setup guide for AI CLI tools in WSL/Ubuntu environments.

**Last Updated:** November 2025
**Environment:** WSL/Ubuntu 20.04+

---

## Table of Contents

1. [Gemini CLI - Google AI](#1-gemini-cli---google-ai)
2. [Claude Code - Anthropic](#2-claude-code---anthropic)
3. [OpenAI Codex CLI](#3-openai-codex-cli)
4. [GitHub Copilot CLI](#4-github-copilot-cli)
5. [ElevenLabs CLI](#5-elevenlabs-cli)
6. [Suno AI](#6-suno-ai)
7. [Ableton Live](#7-ableton-live)
8. [CodeSandbox CLI](#8-codesandbox-cli)

---

## 1. Gemini CLI - Google AI

### Official CLI Tool
**YES** - Official open-source CLI from Google
**GitHub:** https://github.com/google-gemini/gemini-cli
**Released:** June 2025

### Installation Methods

#### Method 1: NPM (Recommended)
```bash
# Requires Node.js 20.x or higher
npm install -g @google/gemini-cli
```

#### Method 2: npx (No Installation)
```bash
# Run without installing globally
npx @google/gemini-cli
```

#### Method 3: Docker
```bash
# Pull official Docker image
docker pull google/gemini-cli:latest

# Run with API key
docker run -e GEMINI_API_KEY=your_key google/gemini-cli:latest
```

### Prerequisites
- **Node.js:** Version 20.x or higher
  - **Important:** Ubuntu 24.04 LTS ships with Node.js 18 - you'll need to upgrade

```bash
# Install Node.js 20.x on Ubuntu
curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
sudo apt install -y nodejs
```

### Authentication
- **Method:** Google Account sign-in (OAuth)
- **API Key:** Optional - can use personal Google account
- **Free Tier:**
  - 60 requests/minute
  - 1,000 requests/day
  - No special Gemini subscription required

### Features
- Access to Gemini 2.5 Pro with 1M token context window
- Built-in tools: Google Search grounding, file operations, shell commands, web fetching
- MCP (Model Context Protocol) support for custom integrations
- Docker MCP Toolkit integration available

### Limitations
- Requires internet connection
- Rate limits apply on free tier
- Node.js version requirement may require system updates

---

## 2. Claude Code - Anthropic

### Official CLI Tool
**YES** - Official CLI from Anthropic
**Documentation:** https://docs.anthropic.com/en/docs/claude-code/setup

### Installation Methods

#### Method 1: Native Installer (Recommended)
```bash
# Install latest version
curl -fsSL https://claude.ai/install.sh | bash

# Install specific version
curl -fsSL https://claude.ai/install.sh | bash -s 1.0.58
```

#### Method 2: NPM
```bash
# Install Node.js 20.x first
curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
sudo apt install -y nodejs

# Install Claude Code globally (DO NOT use sudo)
npm install -g @anthropic-ai/claude-code
```

#### Method 3: Docker (Community)
```bash
# Community Docker image examples
docker pull ghcr.io/rchgrav/claudebox
docker pull ghcr.io/zeeno-atl/claude-code
```

### Prerequisites
- **Node.js:** Version 18 or higher
- **OS:** Ubuntu 20.04+ or Debian 10+
- **Billing:** Active billing at console.anthropic.com OR Claude Pro/Max subscription

### Authentication
- **Method:** OAuth via Claude Console
- **Options:**
  1. Claude Console with active billing
  2. Claude Pro or Max subscription (unified)
- Launch `claude` command to start authentication flow

### First Run
```bash
# Navigate to your project directory
cd /path/to/your/project

# Start Claude Code (initiates auth)
claude
```

### Docker Features
- **Official DevContainer:** Supported by Anthropic
- **Security:** Restricted outbound connections to whitelisted domains only
- **Community Images:** Available for isolated environments
- **Benefits:**
  - Enhanced isolation and security
  - Cross-platform compatibility
  - Sandboxed environment

### Limitations
- **IMPORTANT:** Do NOT use `sudo` with npm installation (causes permission issues)
- Requires active subscription or billing
- Internet connection required for API access

---

## 3. OpenAI Codex CLI

### Official CLI Tool
**YES** - Official CLI from OpenAI
**GitHub:** https://github.com/openai/codex
**Announced:** April 16, 2025

### Installation Methods

#### NPM Installation (Primary Method)
```bash
# Update system
sudo apt update -y && sudo apt upgrade -y

# Install Node.js 22.x (recommended)
curl -fsSL https://deb.nodesource.com/setup_22.x | sudo -E bash -
sudo apt install -y nodejs

# Install Codex CLI globally
sudo npm install -g @openai/codex

# Or upgrade existing installation
codex --upgrade
```

### Prerequisites
- **Node.js:** Version 16+ (22.x recommended)
- **OS Support:** Ubuntu 20.04 LTS+ officially supported
  - Enterprise: Ubuntu 22.04 LTS or 24.04 LTS recommended
- **Built with:** Rust (for performance and efficiency)

### Authentication

#### Option 1: ChatGPT Account (Recommended)
```bash
# Launch Codex and sign in when prompted
codex

# Sign in with ChatGPT Plus, Pro, Business, Edu, or Enterprise account
# Includes usage credits
```

#### Option 2: API Key
```bash
# For fine-grained control
# You'll be prompted to provide your OpenAI API key
```

### Configuration
- **Config File:** `~/.codex/config.toml`
- Rich set of configuration options available
- Zero-setup installation - single command gets you started

### Docker Support
```bash
# Official base Docker image
# Repository: openai/codex-universal
# Hosted on GitHub Container Registry

# Pull the base image
docker pull ghcr.io/openai/codex-universal:latest

# Run with environment variables
docker run -e OPENAI_API_KEY=your_key ghcr.io/openai/codex-universal
```

### Features
- Lightweight local application
- Connects to OpenAI's cloud-based language models
- Built in Rust for exceptional performance
- Supports ChatGPT account integration (includes credits)

### Limitations
- Requires ChatGPT Plus/Pro/Business/Edu/Enterprise OR OpenAI API key with credits
- Internet connection required
- API usage costs apply (unless using included ChatGPT credits)

---

## 4. GitHub Copilot CLI

### Official CLI Tool
**YES** - Official CLI from GitHub
**Documentation:** https://docs.github.com/en/copilot/how-tos/set-up/install-copilot-cli

### Installation Methods

#### Method 1: NPM (Standalone)
```bash
# Install Node.js 16+ first
curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
sudo apt install -y nodejs

# Install Copilot CLI globally
npm install -g @github/copilot

# Launch
copilot
```

#### Method 2: GitHub CLI Extension
```bash
# Install GitHub CLI first
# See: https://github.com/cli/cli#installation

# Authenticate to GitHub CLI
gh auth login

# Install Copilot extension
gh extension install github/gh-copilot

# Use via gh command
gh copilot suggest "your command description"
gh copilot explain "command to explain"
```

### Prerequisites
- **Node.js:** Version 16 or newer (for npm method)
- **Node Version Manager:** Recommended for WSL
- **GitHub CLI:** Required for extension method
- **Subscription:** Active GitHub Copilot subscription

### Subscription Requirements
One of the following is required:
- GitHub Copilot Pro
- GitHub Copilot Pro+
- GitHub Copilot Business
- GitHub Copilot Enterprise

### Platform Support
- **Linux:** Full support
- **macOS:** Full support
- **Windows:** Via WSL or PowerShell (experimental in PowerShell)

### WSL-Specific Notes
```bash
# Install Node.js via Node Version Manager (recommended for WSL)
curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.0/install.sh | bash
source ~/.bashrc
nvm install 20
nvm use 20

# Then install Copilot
npm install -g @github/copilot
```

### Features
- Command suggestion and explanation
- Natural language to command translation
- Integration with GitHub CLI workflow

### Limitations
- Requires paid Copilot subscription (no free tier)
- Windows PowerShell support is experimental
- Internet connection required

---

## 5. ElevenLabs CLI

### Official CLI Tool
**YES** - Official CLI from ElevenLabs
**GitHub:** https://github.com/elevenlabs/cli
**Documentation:** https://elevenlabs.io/docs/agents-platform/operate/cli

### Installation Methods

#### Option 1: pnpm
```bash
# Install pnpm if needed
npm install -g pnpm

# Install ElevenLabs CLI
pnpm install -g @elevenlabs/cli
```

#### Option 2: npm
```bash
npm install -g @elevenlabs/cli
```

#### Option 3: npx (One-time usage)
```bash
npx @elevenlabs/cli init
```

### Prerequisites
- **Node.js:** Version 16.0.0 or higher
- **Ubuntu/Linux Dependencies:**
  - PortAudio (required for audio processing)

```bash
# Install PortAudio on Ubuntu
sudo apt update
sudo apt install portaudio19-dev
```

### Authentication

#### Method 1: CLI Login
```bash
elevenlabs auth login
```

#### Method 2: Environment Variable
```bash
export ELEVENLABS_API_KEY="your_api_key_here"
```

#### Method 3: Secure Storage
The CLI stores API keys securely with fallback options:
1. Environment Variable (`ELEVENLABS_API_KEY`)
2. OS Keychain
3. Secure File (`~/.elevenlabs/api_key`)

### Usage
```bash
# After installation, the 'elevenlabs' command is available globally
elevenlabs --help

# Initialize a new project
elevenlabs init

# Login to your account
elevenlabs auth login
```

### Features
- Voice agent management and deployment
- Local scratch pad for AI agent reasoning
- Integration with coding agents (like Claude Code)
- Conversational AI CLI capabilities

### Docker Support
- Not officially documented
- Can be containerized using standard Node.js Docker images

### Limitations
- Requires ElevenLabs API key (paid service)
- Linux requires manual PortAudio installation
- Audio processing requires additional system dependencies

---

## 6. Suno AI

### Official CLI Tool
**NO** - No official CLI exists
**Status:** API not officially released; unofficial implementations available

### Available Options

#### Option 1: Bark CLI (Official Suno Text-to-Audio)
```bash
# Bark is Suno's official text-to-audio model
# Install via pip
pip install git+https://github.com/suno-ai/bark.git

# Run from command line
python -m bark --text "Hello, my name is Suno."
```

#### Option 2: Unofficial Suno API (Python)
```bash
# Create virtual environment
python -m venv suno_music_env
source suno_music_env/bin/activate

# Install unofficial suno-api package
pip install suno-api
```

#### Option 3: gcui-art/suno-api (Self-hosted)
```bash
# Clone repository
git clone https://github.com/gcui-art/suno-api.git
cd suno-api

# Docker installation
docker-compose build
docker-compose up
```

### Prerequisites
- **Python:** 3.8+ (recommended 3.9-3.11)
- **OS:** Ubuntu 20.04+
- **Cookies:** Suno.com authentication cookies required
- **2Captcha:** Paid service needed for some implementations (hCaptcha solving)

### Authentication (Unofficial Methods)
```bash
# Get cookies from suno.com/create:
# 1. Open browser console (F12)
# 2. Navigate to Network tab
# 3. Copy Cookie value from request headers
# 4. Set as environment variable
export SUNO_COOKIE="your_cookie_value"
```

### Limitations
- **No official API or CLI available**
- Unofficial implementations may break with website updates
- Requires web browser cookies for authentication
- Some implementations require paid 2Captcha service
- Rate limits imposed by Suno.com
- Legal/ToS considerations with unofficial API usage

### Recommendations
- Monitor Suno's official announcements for API release
- Use Bark (official) for text-to-audio needs
- Consider unofficial APIs with caution (ToS violations possible)
- Check https://suno.ai and https://help.suno.com for updates

---

## 7. Ableton Live

### Official CLI Tool
**NO** - No official CLI exists
**Native Linux Support:** NO

### Status
- Ableton Live does NOT have native Linux support
- No command-line interface for automation or batch processing
- Users have requested CLI features for years (no official implementation)

### Running Ableton on Ubuntu (Wine Method)

#### Prerequisites
```bash
# Install Wine compatibility layer
sudo apt update
sudo apt install wine winetricks
```

#### Installation via Wine
```bash
# Install Wine dependencies
winetricks

# Download Ableton Live Windows installer
# Install via Wine GUI or command line:
wine AbeletonLiveInstaller.exe

# Launch from command line
wine ~/.wine/drive_c/ProgramData/Ableton/Live\ 12\ Suite/Program/Ableton\ Live\ 12\ Suite.exe
```

### Community Resources
- **GitHub:** https://github.com/BEEFY-JOE/AbletonLiveOnLinux
- Dedicated community for running Ableton on Linux
- Instructions for Ableton Live 12
- Discord group: Ableton on Linux

### Limited Command Line Functionality
```bash
# You CAN supply a project file as argument when launching
wine /path/to/ableton.exe /path/to/project.als
```

### What's NOT Available
- No batch export functionality
- No automation via CLI
- No scripting interface
- No headless rendering

### Docker Support
- Not applicable (Windows application running via Wine)
- No official Docker images
- Wine-based containers would be unnecessarily complex

### Alternatives for CLI/Automation
Consider these Linux-native alternatives for automated music production:
- **Ardour** (Open source DAW with scripting)
- **REAPER** (Native Linux support, ReaScript automation)
- **Bitwig Studio** (Native Linux support, scripting capabilities)

### Limitations
- **Not officially supported on Linux**
- Wine compatibility varies by version
- Performance issues possible
- No CLI automation capabilities
- Audio driver configuration can be complex (ALSA/JACK/PulseAudio)
- Plugin compatibility issues (VST Windows plugins need Wine)

### Recommendation
For CLI-driven music production workflows on Linux, consider using Linux-native DAWs with scripting support instead of Ableton via Wine.

---

## 8. CodeSandbox CLI

### Official CLI Tool
**YES** - Official CLI available
**NPM Package:** https://www.npmjs.com/package/codesandbox
**Documentation:** https://codesandbox.io/docs/tutorial/cli-tool

### Installation Method

#### NPM Installation
```bash
npm install -g codesandbox
```

### Prerequisites
- **Node.js:** Version 14+ recommended
- **npm:** Comes with Node.js

### Usage
```bash
# Navigate to your project directory
cd /path/to/your/project

# Import/deploy to CodeSandbox
codesandbox ./

# Or specify a directory
codesandbox {directory}
```

### Features
- Deploy projects to CodeSandbox
- Create live connection using WebSockets
- Local editor integration
- Quick project sharing

### Authentication
- Login via CLI when prompted
- Uses CodeSandbox account credentials

### Status & Limitations
- **Last Updated:** 4 years ago (version 2.2.3)
- **May not be actively maintained**
- Limited recent development activity
- Consider CodeSandbox web interface as primary tool

### Alternative: CodeSandbox Repositories
CodeSandbox has shifted focus to "Repositories" feature:
- Cloud-based development environment
- Built-in automation via `tasks.json`
- No CLI needed for most workflows
- Access at: https://codesandbox.io/

### Docker Support
- Not officially documented
- Can run in Node.js Docker containers
- Consider using CodeSandbox's cloud environment instead

### Recommendations
- CLI appears to be legacy/maintenance mode
- For modern workflows, use:
  - CodeSandbox Repositories (cloud-based)
  - CodeSandbox web interface
  - Alternative: GitHub Codespaces, GitPod

---

## Quick Reference: Installation Summary

| Tool | Official CLI | Install Command | Auth Required | Docker Available |
|------|-------------|-----------------|---------------|------------------|
| **Gemini** | ✅ Yes | `npm install -g @google/gemini-cli` | Google Account (Free tier) | ✅ Yes |
| **Claude Code** | ✅ Yes | `curl -fsSL https://claude.ai/install.sh \| bash` | Yes (Paid) | ✅ Community |
| **Codex** | ✅ Yes | `npm install -g @openai/codex` | Yes (ChatGPT+ or API key) | ✅ Yes |
| **Copilot CLI** | ✅ Yes | `npm install -g @github/copilot` | Yes (Subscription) | ❌ No |
| **ElevenLabs** | ✅ Yes | `npm install -g @elevenlabs/cli` | Yes (API key) | ⚠️ Unofficial |
| **Suno** | ❌ No | Unofficial APIs only | Cookies required | ⚠️ Unofficial |
| **Ableton** | ❌ No | Wine required | License | ❌ No |
| **CodeSandbox** | ⚠️ Legacy | `npm install -g codesandbox` | CodeSandbox account | ⚠️ Unofficial |

---

## Common Prerequisites for All Tools

### Node.js Installation (Most Tools)
```bash
# Install Node.js 20.x LTS (recommended)
curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
sudo apt install -y nodejs

# Verify installation
node --version
npm --version
```

### Python Installation (Suno/Bark)
```bash
# Install Python 3.11
sudo apt update
sudo apt install python3.11 python3.11-venv python3-pip
```

### System Updates
```bash
# Always update before installing
sudo apt update && sudo apt upgrade -y
```

---

## Cost Summary

| Tool | Free Tier | Paid Plans | API Costs |
|------|-----------|------------|-----------|
| **Gemini** | ✅ 60 req/min, 1K/day | Cloud pricing varies | Pay-per-use available |
| **Claude Code** | ❌ No free tier | Pro: $20/mo, Console: pay-per-use | API: $3-$15 per MTok |
| **Codex** | ⚠️ Limited (ChatGPT+) | ChatGPT Plus: $20/mo | API: $0.150-$2/MTok |
| **Copilot CLI** | ❌ No free tier | Pro: $10/mo, Business: $19/user/mo | Included in subscription |
| **ElevenLabs** | ✅ Limited | Starter: $5/mo, Creator: $22/mo | Pay-per-character |
| **Suno** | ✅ Web limited | Pro: $10/mo, Premier: $30/mo | No official API |
| **Ableton** | ❌ No | Intro: $99, Standard: $449, Suite: $749 | One-time purchase |
| **CodeSandbox** | ✅ Yes | Pro: $9/mo, Team plans available | Included |

---

## Troubleshooting Common Issues

### Node.js Version Issues
```bash
# Check current version
node --version

# If too old, update via NodeSource
curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
sudo apt install -y nodejs

# Or use nvm for multiple versions
curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.0/install.sh | bash
nvm install 20
nvm use 20
```

### Permission Issues (npm)
```bash
# NEVER use sudo with npm install -g for these tools
# If you encounter permission errors, fix npm permissions:

# Change npm's default directory
mkdir ~/.npm-global
npm config set prefix '~/.npm-global'

# Add to PATH in ~/.bashrc or ~/.zshrc
echo 'export PATH=~/.npm-global/bin:$PATH' >> ~/.bashrc
source ~/.bashrc
```

### WSL Networking Issues
```bash
# If tools can't connect to internet in WSL
# Check WSL networking
ping google.com

# Restart WSL networking
# In PowerShell (Admin):
# wsl --shutdown
# wsl

# Check DNS resolution
cat /etc/resolv.conf
```

### Docker Issues in WSL
```bash
# Install Docker in WSL2
sudo apt update
sudo apt install docker.io
sudo service docker start

# Or use Docker Desktop for Windows with WSL2 backend
# Download from: https://www.docker.com/products/docker-desktop
```

---

## Security Best Practices

### API Key Management
```bash
# Never hardcode API keys in scripts
# Use environment variables

# Add to ~/.bashrc or ~/.zshrc
echo 'export OPENAI_API_KEY="your-key-here"' >> ~/.bashrc
echo 'export ANTHROPIC_API_KEY="your-key-here"' >> ~/.bashrc
echo 'export ELEVENLABS_API_KEY="your-key-here"' >> ~/.bashrc
source ~/.bashrc

# Or use .env files (never commit to git)
# Add to .gitignore:
echo '.env' >> .gitignore
```

### File Permissions
```bash
# Protect config files containing sensitive data
chmod 600 ~/.config/claude/config.json
chmod 600 ~/.codex/config.toml
chmod 600 ~/.elevenlabs/api_key
```

### Docker Security
```bash
# Run containers with limited permissions
docker run --user $(id -u):$(id -g) ...

# Use read-only file systems when possible
docker run --read-only ...

# Limit network access
docker run --network none ...
```

---

## Additional Resources

### Official Documentation Links
- **Gemini CLI:** https://github.com/google-gemini/gemini-cli
- **Claude Code:** https://docs.anthropic.com/en/docs/claude-code/setup
- **OpenAI Codex:** https://github.com/openai/codex
- **GitHub Copilot:** https://docs.github.com/en/copilot
- **ElevenLabs:** https://elevenlabs.io/docs
- **Suno:** https://help.suno.com
- **CodeSandbox:** https://codesandbox.io/docs

### Community Resources
- **Ableton on Linux:** https://github.com/BEEFY-JOE/AbletonLiveOnLinux
- **WSL Documentation:** https://docs.microsoft.com/en-us/windows/wsl/
- **Docker Documentation:** https://docs.docker.com/

---

## Sources

This guide was compiled from the following sources:

### Gemini CLI
- [How to Install Gemini CLI on Ubuntu - OMG! Ubuntu](https://www.omgubuntu.co.uk/2025/07/how-to-install-gemini-cli-on-ubuntu)
- [GitHub - google-gemini/gemini-cli](https://github.com/google-gemini/gemini-cli)
- [Gemini CLI | Gemini for Google Cloud](https://cloud.google.com/gemini/docs/codeassist/gemini-cli)
- [How to Setup Gemini CLI + Docker MCP Toolkit](https://www.ajeetraina.com/how-to-setup-gemini-cli-docker-mcp-toolkit-for-ai-assisted-development/)

### Claude Code
- [Set up Claude Code - Anthropic](https://docs.anthropic.com/en/docs/claude-code/setup)
- [Install WSL & Claude Code on Windows — Complete Guide 2025](https://jewelhuq.medium.com/install-wsl-claude-code-on-windows-complete-guide-2025-873bd4a29478)
- [GitHub - deepworks-net/docker.claude-code](https://github.com/deepworks-net/docker.claude-code)
- [Development containers - Claude Docs](https://docs.claude.com/en/docs/claude-code/devcontainer)

### OpenAI Codex
- [How to Install Codex CLI on Ubuntu Linux: Complete 2025 Guide](https://itecsonline.com/post/how-to-codex-cli-linux)
- [GitHub - openai/codex](https://github.com/openai/codex)
- [GitHub - openai/codex-universal](https://github.com/openai/codex-universal)
- [OpenAI Codex CLI – Getting Started | OpenAI Help Center](https://help.openai.com/en/articles/11096431-openai-codex-cli-getting-started)

### GitHub Copilot CLI
- [Installing GitHub Copilot CLI - GitHub Docs](https://docs.github.com/en/copilot/how-tos/set-up/install-copilot-cli)
- [GitHub Copilot CLI · GitHub](https://github.com/features/copilot/cli/)
- [GitHub - github/copilot-cli](https://github.com/github/copilot-cli)

### ElevenLabs
- [ElevenLabs CLI | ElevenLabs Documentation](https://elevenlabs.io/docs/agents-platform/operate/cli)
- [GitHub - elevenlabs/cli](https://github.com/elevenlabs/cli)
- [Conversational AI CLI | ElevenLabs Documentation](https://elevenlabs.io/docs/conversational-ai/libraries/agents-cli)

### Suno AI
- [GitHub - gcui-art/suno-api](https://github.com/gcui-art/suno-api)
- [suno-api · PyPI](https://pypi.org/project/suno-api/)
- [Command Line Interface | suno-ai/bark](https://deepwiki.com/suno-ai/bark/3.2-command-line-interface)

### Ableton Live
- [Linux and Ableton Live: A Comprehensive Guide](https://linuxvox.com/blog/linux-ableton-live/)
- [GitHub - BEEFY-JOE/AbletonLiveOnLinux](https://github.com/BEEFY-JOE/AbletonLiveOnLinux)
- [Ableton Forum - Ableton Live command Line](https://forum.ableton.com/viewtopic.php?t=174795)

### CodeSandbox
- [codesandbox - npm](https://www.npmjs.com/package/codesandbox)
- [Install CLI tools and global modules – CodeSandbox](https://codesandbox.io/docs/tutorial/cli-tool)
- [Sandboxes CLI & API – CodeSandbox](https://codesandbox.io/docs/learn/browser-sandboxes/cli-api)

---

**Document Version:** 1.0
**Last Updated:** November 22, 2025
**Maintained for:** WSL/Ubuntu 20.04+
