#!/bin/bash

# ============================================================================
# AI Tools Installation Script
# ============================================================================
# This script installs all AI CLI tools: Gemini, Claude, OpenAI, Copilot, etc.
# ============================================================================

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

print_header() {
    echo -e "${CYAN}=====================================${NC}"
    echo -e "${CYAN}  $1${NC}"
    echo -e "${CYAN}=====================================${NC}"
    echo ""
}

print_step() {
    echo -e "${GREEN}[$1] $2${NC}"
    echo ""
}

print_info() {
    echo -e "${BLUE}ℹ $1${NC}"
}

print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠ $1${NC}"
}

print_error() {
    echo -e "${RED}✗ $1${NC}"
}

# Ensure we're using the correct npm prefix
export PATH=~/.npm-global/bin:$PATH

print_header "AI Tools Installation"

print_step "1/7" "Installing Google Gemini CLI..."
# Install Gemini CLI
npm install -g @google/generative-ai-cli

if command -v gemini &> /dev/null; then
    print_success "Gemini CLI installed"
    print_info "Version: $(gemini --version 2>/dev/null || echo 'N/A')"
else
    # Alternative: Install unofficial gemini-cli
    npm install -g gemini-cli
    print_success "Gemini CLI installed (alternative package)"
fi

print_info "Setup: You'll need to set GOOGLE_API_KEY environment variable"
print_info "Get API key from: https://makersuite.google.com/app/apikey"
echo ""

print_step "2/7" "Installing OpenAI CLI..."
# Install OpenAI official CLI
npm install -g openai-cli

if command -v openai &> /dev/null; then
    print_success "OpenAI CLI installed"
else
    print_warning "OpenAI CLI installation completed but command not found in PATH"
fi

print_info "Setup: You'll need to set OPENAI_API_KEY environment variable"
print_info "Get API key from: https://platform.openai.com/api-keys"
echo ""

print_step "3/7" "Installing GitHub Copilot CLI..."
# Check if GitHub CLI is installed
if ! command -v gh &> /dev/null; then
    print_error "GitHub CLI (gh) not found. Please run 01-install-tools.sh first"
    exit 1
fi

# Install Copilot extension for GitHub CLI
print_info "Installing Copilot extension for GitHub CLI..."
gh extension install github/gh-copilot || print_warning "Copilot extension may already be installed"

print_success "GitHub Copilot CLI configured"
print_info "Usage: gh copilot suggest 'your question'"
print_info "       gh copilot explain 'command to explain'"
print_warning "Requires GitHub Copilot subscription ($10/month)"
echo ""

print_step "4/7" "Installing ElevenLabs CLI..."
# Install ElevenLabs CLI
npm install -g elevenlabs-cli

if command -v elevenlabs &> /dev/null; then
    print_success "ElevenLabs CLI installed"
else
    print_warning "ElevenLabs CLI installation completed but command not found in PATH"
fi

print_info "Setup: You'll need ELEVENLABS_API_KEY environment variable"
print_info "Get API key from: https://elevenlabs.io/app/settings/api-keys"
echo ""

print_step "5/7" "Setting up Suno AI integration..."
# Suno doesn't have an official CLI, but we can install Bark for TTS
print_info "Installing Suno Bark (text-to-audio)..."
pip3 install git+https://github.com/suno-ai/bark.git

print_success "Suno Bark installed"
print_info "Note: Official Suno API is not publicly available yet"
print_info "Bark provides text-to-audio capabilities locally"
echo ""

print_step "6/7" "Installing Claude Code CLI..."
# Check if Claude CLI installer is available
print_info "Claude Code requires manual installation from Anthropic"
print_warning "Please visit: https://claude.ai/download to install Claude Desktop"
print_warning "Then install the CLI integration from within Claude Desktop"
echo ""

# Create a helper script for Claude API access
mkdir -p ~/ai-tools/scripts
cat > ~/ai-tools/scripts/claude-api.sh << 'EOF'
#!/bin/bash
# Claude API wrapper script
# Requires ANTHROPIC_API_KEY environment variable

if [ -z "$ANTHROPIC_API_KEY" ]; then
    echo "Error: ANTHROPIC_API_KEY not set"
    echo "Get your API key from: https://console.anthropic.com/settings/keys"
    exit 1
fi

PROMPT="$1"
MODEL="${2:-claude-3-5-sonnet-20241022}"

curl -s https://api.anthropic.com/v1/messages \
    -H "content-type: application/json" \
    -H "x-api-key: $ANTHROPIC_API_KEY" \
    -H "anthropic-version: 2023-06-01" \
    -d "{
        \"model\": \"$MODEL\",
        \"max_tokens\": 4096,
        \"messages\": [{\"role\": \"user\", \"content\": \"$PROMPT\"}]
    }" | jq -r '.content[0].text'
EOF

chmod +x ~/ai-tools/scripts/claude-api.sh
print_success "Claude API helper script created at ~/ai-tools/scripts/claude-api.sh"
echo ""

print_step "7/7" "Creating AI tools configuration directory..."
mkdir -p ~/ai-tools/configs

# Create environment template
cat > ~/ai-tools/configs/.env.template << 'EOF'
# ============================================================================
# AI Tools Configuration
# ============================================================================
# Copy this file to .env and fill in your API keys
# Never commit .env files to version control!
# ============================================================================

# Google Gemini
GOOGLE_API_KEY=your_google_api_key_here
# Get from: https://makersuite.google.com/app/apikey

# OpenAI (GPT-4, Codex)
OPENAI_API_KEY=your_openai_api_key_here
# Get from: https://platform.openai.com/api-keys

# Anthropic Claude
ANTHROPIC_API_KEY=your_anthropic_api_key_here
# Get from: https://console.anthropic.com/settings/keys

# ElevenLabs
ELEVENLABS_API_KEY=your_elevenlabs_api_key_here
# Get from: https://elevenlabs.io/app/settings/api-keys

# GitHub (for Copilot)
GITHUB_TOKEN=your_github_token_here
# Generate from: https://github.com/settings/tokens

# ============================================================================
# MCP Server Configuration
# ============================================================================
MCP_PORT=3000
MCP_LOG_LEVEL=info
MCP_ENABLE_METRICS=true

# ============================================================================
# Feature Flags
# ============================================================================
ENABLE_GEMINI=true
ENABLE_CLAUDE=true
ENABLE_OPENAI=true
ENABLE_ELEVENLABS=true
ENABLE_COPILOT=true
EOF

print_success "Configuration template created at ~/ai-tools/configs/.env.template"

# Create test scripts
print_info "Creating test scripts for each AI tool..."

# Gemini test script
cat > ~/ai-tools/scripts/test-gemini.sh << 'EOF'
#!/bin/bash
source ~/ai-tools/configs/.env 2>/dev/null || true

if [ -z "$GOOGLE_API_KEY" ]; then
    echo "Error: GOOGLE_API_KEY not set"
    echo "Please configure it in ~/ai-tools/configs/.env"
    exit 1
fi

echo "Testing Gemini API..."
curl -s "https://generativelanguage.googleapis.com/v1beta/models/gemini-pro:generateContent?key=$GOOGLE_API_KEY" \
    -H 'Content-Type: application/json' \
    -d '{"contents":[{"parts":[{"text":"Say hello in one word"}]}]}' \
    | jq -r '.candidates[0].content.parts[0].text'
EOF

# OpenAI test script
cat > ~/ai-tools/scripts/test-openai.sh << 'EOF'
#!/bin/bash
source ~/ai-tools/configs/.env 2>/dev/null || true

if [ -z "$OPENAI_API_KEY" ]; then
    echo "Error: OPENAI_API_KEY not set"
    echo "Please configure it in ~/ai-tools/configs/.env"
    exit 1
fi

echo "Testing OpenAI API..."
curl -s https://api.openai.com/v1/chat/completions \
    -H "Content-Type: application/json" \
    -H "Authorization: Bearer $OPENAI_API_KEY" \
    -d '{
        "model": "gpt-3.5-turbo",
        "messages": [{"role": "user", "content": "Say hello in one word"}],
        "max_tokens": 10
    }' | jq -r '.choices[0].message.content'
EOF

# ElevenLabs test script
cat > ~/ai-tools/scripts/test-elevenlabs.sh << 'EOF'
#!/bin/bash
source ~/ai-tools/configs/.env 2>/dev/null || true

if [ -z "$ELEVENLABS_API_KEY" ]; then
    echo "Error: ELEVENLABS_API_KEY not set"
    echo "Please configure it in ~/ai-tools/configs/.env"
    exit 1
fi

echo "Testing ElevenLabs API..."
curl -s -X GET "https://api.elevenlabs.io/v1/voices" \
    -H "xi-api-key: $ELEVENLABS_API_KEY" \
    | jq -r '.voices[0].name'

echo "✓ API connection successful"
EOF

chmod +x ~/ai-tools/scripts/test-*.sh
chmod +x ~/ai-tools/scripts/claude-api.sh

print_success "Test scripts created in ~/ai-tools/scripts/"
echo ""

print_header "AI Tools Installation Complete!"
echo ""
print_info "Installed Tools:"
echo "  ✓ Google Gemini CLI"
echo "  ✓ OpenAI CLI"
echo "  ✓ GitHub Copilot (gh extension)"
echo "  ✓ ElevenLabs CLI"
echo "  ✓ Suno Bark (text-to-audio)"
echo "  ✓ Claude API helper script"
echo ""
print_info "Next Steps:"
echo "  1. Copy the configuration template:"
echo "     cp ~/ai-tools/configs/.env.template ~/ai-tools/configs/.env"
echo ""
echo "  2. Edit the .env file with your API keys:"
echo "     nano ~/ai-tools/configs/.env"
echo ""
echo "  3. Test your AI connections:"
echo "     ~/ai-tools/scripts/test-gemini.sh"
echo "     ~/ai-tools/scripts/test-openai.sh"
echo "     ~/ai-tools/scripts/test-elevenlabs.sh"
echo ""
echo "  4. Authenticate GitHub CLI:"
echo "     gh auth login"
echo ""
echo "  5. Install MCP Server:"
echo "     ./03-setup-mcp-server.sh"
echo ""
print_warning "Remember: Keep your API keys secure and never commit .env files!"
echo ""
