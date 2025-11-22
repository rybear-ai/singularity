#!/bin/bash

# ============================================================================
# Ubuntu Tools Installation Script
# ============================================================================
# This script installs all necessary tools and dependencies for the multi-AI
# workspace including Node.js, Python, Docker, and system utilities
# ============================================================================

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Print functions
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

# Check if running in WSL
if ! grep -qi microsoft /proc/version; then
    print_warning "This script is designed for WSL (Windows Subsystem for Linux)"
    read -p "Continue anyway? (y/n) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
fi

print_header "Multi-AI Workspace Setup - Ubuntu Installation"

print_step "1/10" "Updating system packages..."
sudo apt update
sudo apt upgrade -y
print_success "System updated"

print_step "2/10" "Installing essential build tools..."
sudo apt install -y \
    build-essential \
    curl \
    wget \
    git \
    unzip \
    software-properties-common \
    apt-transport-https \
    ca-certificates \
    gnupg \
    lsb-release \
    jq \
    tree \
    htop \
    vim \
    nano \
    net-tools

print_success "Build tools installed"

print_step "3/10" "Installing Node.js 20 LTS..."
# Remove old Node.js if present
sudo apt remove -y nodejs npm 2>/dev/null || true

# Install Node.js 20 from NodeSource
curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
sudo apt install -y nodejs

# Verify installation
NODE_VERSION=$(node --version)
NPM_VERSION=$(npm --version)
print_info "Node.js version: $NODE_VERSION"
print_info "npm version: $NPM_VERSION"
print_success "Node.js installed"

print_step "4/10" "Installing Python 3 and pip..."
sudo apt install -y \
    python3 \
    python3-pip \
    python3-venv \
    python3-dev

# Upgrade pip
python3 -m pip install --upgrade pip

PYTHON_VERSION=$(python3 --version)
PIP_VERSION=$(pip3 --version)
print_info "Python version: $PYTHON_VERSION"
print_info "pip version: $PIP_VERSION"
print_success "Python installed"

print_step "5/10" "Installing Docker..."
# Remove old Docker if present
sudo apt remove -y docker docker-engine docker.io containerd runc 2>/dev/null || true

# Add Docker's official GPG key
sudo install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
sudo chmod a+r /etc/apt/keyrings/docker.gpg

# Add Docker repository
echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu \
  $(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

# Install Docker
sudo apt update
sudo apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

# Add current user to docker group
sudo usermod -aG docker $USER

# Start Docker service
sudo service docker start

DOCKER_VERSION=$(docker --version)
print_info "Docker version: $DOCKER_VERSION"
print_success "Docker installed"
print_warning "You may need to log out and back in for Docker group permissions to take effect"

print_step "6/10" "Installing GitHub CLI..."
# Add GitHub CLI repository
curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg | sudo dd of=/usr/share/keyrings/githubcli-archive-keyring.gpg
sudo chmod go+r /usr/share/keyrings/githubcli-archive-keyring.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" | sudo tee /etc/apt/sources.list.d/github-cli.list > /dev/null

sudo apt update
sudo apt install -y gh

GH_VERSION=$(gh --version | head -n 1)
print_info "GitHub CLI version: $GH_VERSION"
print_success "GitHub CLI installed"

print_step "7/10" "Installing audio libraries for ElevenLabs..."
# PortAudio is required for ElevenLabs CLI
sudo apt install -y \
    portaudio19-dev \
    libsndfile1-dev \
    ffmpeg

print_success "Audio libraries installed"

print_step "8/10" "Setting up global npm packages..."
# Create npm global directory to avoid permission issues
mkdir -p ~/.npm-global
npm config set prefix '~/.npm-global'

# Add to PATH if not already there
if ! grep -q "npm-global/bin" ~/.bashrc; then
    echo 'export PATH=~/.npm-global/bin:$PATH' >> ~/.bashrc
fi

# Source the updated PATH for current session
export PATH=~/.npm-global/bin:$PATH

print_success "npm global directory configured"

print_step "9/10" "Installing useful CLI tools..."
# Install useful global npm packages
npm install -g \
    typescript \
    ts-node \
    nodemon \
    pm2 \
    http-server \
    npm-check-updates

print_success "CLI tools installed"

print_step "10/10" "Verifying installation..."
echo ""
print_info "System Information:"
echo "  OS: $(lsb_release -d | cut -f2-)"
echo "  Kernel: $(uname -r)"
echo "  Node.js: $(node --version)"
echo "  npm: $(npm --version)"
echo "  Python: $(python3 --version)"
echo "  pip: $(pip3 --version | cut -d' ' -f1-2)"
echo "  Docker: $(docker --version | cut -d' ' -f1-3)"
echo "  Git: $(git --version)"
echo "  GitHub CLI: $(gh --version | head -n 1 | cut -d' ' -f1-3)"
echo ""

print_success "All core tools installed successfully!"
echo ""
print_header "Installation Complete!"
echo ""
print_info "Next Steps:"
echo "  1. Log out and back in (for Docker group permissions)"
echo "  2. Run: ./02-install-ai-tools.sh"
echo "  3. Configure API keys in ~/ai-tools/configs"
echo ""
print_warning "Important: Some changes require a new terminal session to take effect"
print_info "Run: exec bash"
echo ""
