# ⚡ Quick Setup - Multi-AI Workspace

**Get up and running in 90 minutes!**

This is the fast-track guide. For detailed explanations, see [SETUP_GUIDE.md](SETUP_GUIDE.md).

---

## Part 1: Windows (PowerShell as Admin) - 30 min

```powershell
# Download
cd $env:USERPROFILE\Downloads
git clone https://github.com/rybear-ai/singularity.git
cd singularity\setup\windows

# Run scripts in order
.\01-install-wsl.ps1        # Install WSL2 → Restart
.\02-configure-ubuntu.ps1   # Configure WSL → Shutdown WSL
.\03-setup-vscode.ps1       # Setup VSCode → Open workspace
```

**After each script**: Follow the prompts!

---

## Part 2: Ubuntu - 60 min

Launch Ubuntu from Start Menu:

```bash
# Setup scripts
cd ~/singularity/setup/ubuntu
chmod +x *.sh

# Run in order
./01-install-tools.sh       # 15 min → exec bash when done
./02-install-ai-tools.sh    # 10 min

# Configure API keys
cp ~/ai-tools/configs/.env.template ~/ai-tools/configs/.env
nano ~/ai-tools/configs/.env  # Add your API keys

# Continue setup
./03-setup-mcp-server.sh    # 10 min
```

---

## Part 3: Verify - 5 min

```bash
# Test installations
node --version
docker --version
gh --version

# Authenticate GitHub
gh auth login

# Test AI connection (Gemini is free)
~/ai-tools/scripts/test-gemini.sh

# Start Docker services
cd ~/dev/Singularity
docker-compose up -d
```

---

## ✅ You're Done!

**Your workspace is at**: `D:\Development`

**Quick navigation**:
```bash
dev         # → D:\Development
projects    # → Projects folder
aitools     # → AI-Tools folder
sing        # → Singularity repo
```

**Try it out**:
```bash
# Create your first project
apps
npx create-next-app test-app
cd test-app
code .
```

---

## 🔑 API Keys Needed

Get these as you go (some have free tiers):

- **Gemini**: https://makersuite.google.com/app/apikey ✅ FREE
- **OpenAI**: https://platform.openai.com/api-keys
- **Anthropic**: https://console.anthropic.com/settings/keys
- **ElevenLabs**: https://elevenlabs.io/app/settings/api-keys ✅ FREE tier
- **GitHub**: https://github.com/settings/tokens

---

## 📚 Full Documentation

- **[SETUP_GUIDE.md](SETUP_GUIDE.md)** - Complete guide with troubleshooting
- **[MCP_ARCHITECTURE_DESIGN.md](MCP_ARCHITECTURE_DESIGN.md)** - MCP server details
- **[AI_CLI_INSTALLATION_GUIDE.md](AI_CLI_INSTALLATION_GUIDE.md)** - AI tools reference

---

## 🆘 Problems?

Check [SETUP_GUIDE.md - Troubleshooting](SETUP_GUIDE.md#troubleshooting) section!

**Happy creating!** 🚀
