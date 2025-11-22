#!/bin/bash

# ============================================================================
# MCP Server Setup Script
# ============================================================================
# This script sets up the Model Context Protocol server for unified AI access
# ============================================================================

set -e  # Exit on error

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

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

print_header "MCP Server Setup"

# Check if we're in the right location
if [ ! -d "$HOME/singularity" ]; then
    print_error "Singularity directory not found at ~/singularity"
    print_info "Make sure you've run the Windows setup scripts first"
    exit 1
fi

MCP_DIR="$HOME/ai-tools/mcp-server"

print_step "1/8" "Creating MCP server directory structure..."
mkdir -p "$MCP_DIR"/{src,dist,config,logs}
mkdir -p "$MCP_DIR/src"/{core,providers,tools,transports,utils}
mkdir -p "$MCP_DIR/src/providers"/{anthropic,openai,google,elevenlabs}

print_success "Directory structure created"

print_step "2/8" "Copying MCP architecture files from Singularity..."
# Copy the MCP server files that were created by the agent
if [ -f "$HOME/singularity/package.json" ]; then
    cp "$HOME/singularity/package.json" "$MCP_DIR/"
    print_success "package.json copied"
else
    print_warning "package.json not found in singularity, will create a new one"
fi

if [ -f "$HOME/singularity/tsconfig.json" ]; then
    cp "$HOME/singularity/tsconfig.json" "$MCP_DIR/"
    print_success "tsconfig.json copied"
fi

if [ -f "$HOME/singularity/tsup.config.ts" ]; then
    cp "$HOME/singularity/tsup.config.ts" "$MCP_DIR/"
    print_success "tsup.config.ts copied"
fi

# Copy source files if they exist
if [ -d "$HOME/singularity/src" ]; then
    cp -r "$HOME/singularity/src"/* "$MCP_DIR/src/" 2>/dev/null || true
    print_success "Source files copied"
fi

# Copy config files if they exist
if [ -d "$HOME/singularity/config" ]; then
    cp -r "$HOME/singularity/config"/* "$MCP_DIR/config/" 2>/dev/null || true
    print_success "Config files copied"
fi

print_step "3/8" "Creating package.json if not exists..."
if [ ! -f "$MCP_DIR/package.json" ]; then
    cat > "$MCP_DIR/package.json" << 'EOF'
{
  "name": "multi-ai-mcp-server",
  "version": "1.0.0",
  "description": "Model Context Protocol server for unified multi-AI access",
  "main": "dist/index.js",
  "type": "module",
  "scripts": {
    "build": "tsup",
    "dev": "tsup --watch",
    "start": "node dist/index.js",
    "test": "vitest",
    "lint": "eslint src",
    "clean": "rm -rf dist"
  },
  "keywords": ["mcp", "ai", "claude", "gemini", "openai"],
  "author": "",
  "license": "MIT",
  "dependencies": {
    "@modelcontextprotocol/sdk": "^1.0.4",
    "@anthropic-ai/sdk": "^0.32.1",
    "openai": "^4.77.0",
    "@google/generative-ai": "^0.21.0",
    "elevenlabs-node": "^1.2.2",
    "express": "^4.21.2",
    "winston": "^3.17.0",
    "zod": "^3.24.1",
    "dotenv": "^16.4.7"
  },
  "devDependencies": {
    "@types/node": "^22.10.2",
    "@types/express": "^5.0.0",
    "typescript": "^5.7.2",
    "tsup": "^8.3.5",
    "vitest": "^2.1.8",
    "eslint": "^9.17.0"
  }
}
EOF
    print_success "package.json created"
fi

print_step "4/8" "Creating TypeScript configuration..."
if [ ! -f "$MCP_DIR/tsconfig.json" ]; then
    cat > "$MCP_DIR/tsconfig.json" << 'EOF'
{
  "compilerOptions": {
    "target": "ES2022",
    "module": "ESNext",
    "lib": ["ES2022"],
    "moduleResolution": "bundler",
    "outDir": "./dist",
    "rootDir": "./src",
    "strict": true,
    "esModuleInterop": true,
    "skipLibCheck": true,
    "forceConsistentCasingInFileNames": true,
    "resolveJsonModule": true,
    "declaration": true,
    "declarationMap": true,
    "sourceMap": true,
    "types": ["node"]
  },
  "include": ["src/**/*"],
  "exclude": ["node_modules", "dist"]
}
EOF
    print_success "tsconfig.json created"
fi

print_step "5/8" "Creating build configuration..."
if [ ! -f "$MCP_DIR/tsup.config.ts" ]; then
    cat > "$MCP_DIR/tsup.config.ts" << 'EOF'
import { defineConfig } from 'tsup';

export default defineConfig({
  entry: ['src/index.ts'],
  format: ['esm'],
  dts: true,
  sourcemap: true,
  clean: true,
  shims: true,
});
EOF
    print_success "tsup.config.ts created"
fi

print_step "6/8" "Creating environment configuration..."
if [ ! -f "$MCP_DIR/.env.example" ]; then
    cat > "$MCP_DIR/.env.example" << 'EOF'
# AI Provider API Keys
ANTHROPIC_API_KEY=your_anthropic_key
OPENAI_API_KEY=your_openai_key
GOOGLE_API_KEY=your_google_key
ELEVENLABS_API_KEY=your_elevenlabs_key

# Server Configuration
MCP_PORT=3000
MCP_LOG_LEVEL=info
MCP_ENABLE_METRICS=true

# Default Provider
DEFAULT_AI_PROVIDER=claude

# Rate Limiting (requests per minute)
RATE_LIMIT_CLAUDE=50
RATE_LIMIT_OPENAI=60
RATE_LIMIT_GEMINI=60
EOF
    print_success ".env.example created"
fi

# Create .env from template if not exists
if [ ! -f "$MCP_DIR/.env" ]; then
    # Check if we have API keys in the ai-tools config
    if [ -f "$HOME/ai-tools/configs/.env" ]; then
        print_info "Copying API keys from ~/ai-tools/configs/.env"
        cp "$HOME/ai-tools/configs/.env" "$MCP_DIR/.env"

        # Add MCP-specific settings
        echo "" >> "$MCP_DIR/.env"
        echo "# MCP Server Configuration" >> "$MCP_DIR/.env"
        echo "MCP_PORT=3000" >> "$MCP_DIR/.env"
        echo "MCP_LOG_LEVEL=info" >> "$MCP_DIR/.env"
        echo "MCP_ENABLE_METRICS=true" >> "$MCP_DIR/.env"
        echo "DEFAULT_AI_PROVIDER=claude" >> "$MCP_DIR/.env"

        print_success ".env created with your API keys"
    else
        cp "$MCP_DIR/.env.example" "$MCP_DIR/.env"
        print_warning ".env created from template - please configure your API keys"
    fi
fi

print_step "7/8" "Installing dependencies..."
cd "$MCP_DIR"
npm install

print_success "Dependencies installed"

print_step "8/8" "Creating starter implementation..."
# Create a minimal index.ts if it doesn't exist
if [ ! -f "$MCP_DIR/src/index.ts" ]; then
    cat > "$MCP_DIR/src/index.ts" << 'EOF'
#!/usr/bin/env node

/**
 * Multi-AI MCP Server
 * Unified interface for Claude, Gemini, OpenAI, and more
 */

import { Server } from '@modelcontextprotocol/sdk/server/index.js';
import { StdioServerTransport } from '@modelcontextprotocol/sdk/server/stdio.js';
import {
  CallToolRequestSchema,
  ListToolsRequestSchema,
} from '@modelcontextprotocol/sdk/types.js';
import dotenv from 'dotenv';

// Load environment variables
dotenv.config();

const server = new Server(
  {
    name: 'multi-ai-mcp-server',
    version: '1.0.0',
  },
  {
    capabilities: {
      tools: {},
    },
  }
);

// Register tools
server.setRequestHandler(ListToolsRequestSchema, async () => {
  return {
    tools: [
      {
        name: 'ai_chat',
        description: 'Send a message to an AI provider (claude, gemini, openai)',
        inputSchema: {
          type: 'object',
          properties: {
            message: {
              type: 'string',
              description: 'The message to send to the AI',
            },
            provider: {
              type: 'string',
              enum: ['claude', 'gemini', 'openai'],
              description: 'Which AI provider to use',
            },
          },
          required: ['message'],
        },
      },
      {
        name: 'ai_status',
        description: 'Check status of all AI providers',
        inputSchema: {
          type: 'object',
          properties: {},
        },
      },
    ],
  };
});

// Handle tool calls
server.setRequestHandler(CallToolRequestSchema, async (request) => {
  const { name, arguments: args } = request.params;

  if (name === 'ai_status') {
    return {
      content: [
        {
          type: 'text',
          text: JSON.stringify({
            claude: !!process.env.ANTHROPIC_API_KEY,
            gemini: !!process.env.GOOGLE_API_KEY,
            openai: !!process.env.OPENAI_API_KEY,
            elevenlabs: !!process.env.ELEVENLABS_API_KEY,
          }, null, 2),
        },
      ],
    };
  }

  if (name === 'ai_chat') {
    // This is a simplified implementation
    // Full implementation would call the respective AI providers
    return {
      content: [
        {
          type: 'text',
          text: `Echo: ${args.message} (from ${args.provider || 'default'} provider)`,
        },
      ],
    };
  }

  throw new Error(`Unknown tool: ${name}`);
});

// Start server
async function main() {
  const transport = new StdioServerTransport();
  await server.connect(transport);
  console.error('Multi-AI MCP Server running on stdio');
}

main().catch((error) => {
  console.error('Server error:', error);
  process.exit(1);
});
EOF
    chmod +x "$MCP_DIR/src/index.ts"
    print_success "Starter implementation created"
fi

# Create README
cat > "$MCP_DIR/README.md" << 'EOF'
# Multi-AI MCP Server

Model Context Protocol server providing unified access to multiple AI providers.

## Supported Providers

- **Claude** (Anthropic)
- **Gemini** (Google)
- **GPT** (OpenAI)
- **ElevenLabs** (Text-to-Speech)

## Quick Start

```bash
# Install dependencies
npm install

# Configure environment
cp .env.example .env
# Edit .env with your API keys

# Build
npm run build

# Start server
npm start

# Or run in development mode
npm run dev
```

## Configuration

Edit `.env` file with your API keys:

```env
ANTHROPIC_API_KEY=your_key
OPENAI_API_KEY=your_key
GOOGLE_API_KEY=your_key
ELEVENLABS_API_KEY=your_key
```

## Development

The server is built using TypeScript and the MCP SDK.

See `MCP_ARCHITECTURE_DESIGN.md` in the Singularity repository for full documentation.

## Usage with Claude Desktop

Add to your Claude Desktop config:

```json
{
  "mcpServers": {
    "multi-ai": {
      "command": "node",
      "args": ["/path/to/dist/index.js"]
    }
  }
}
```

## Usage with VSCode

Configure in `.vscode/settings.json`:

```json
{
  "mcp.servers": {
    "multi-ai": {
      "command": "node",
      "args": ["~/ai-tools/mcp-server/dist/index.js"]
    }
  }
}
```
EOF

print_success "README.md created"

# Try to build
print_info "Attempting initial build..."
if npm run build; then
    print_success "Build successful!"
else
    print_warning "Build failed - this is normal if implementation files are missing"
    print_info "Copy implementation code from ~/singularity/MCP_ARCHITECTURE_DESIGN.md"
fi

echo ""
print_header "MCP Server Setup Complete!"
echo ""
print_info "MCP Server installed at: $MCP_DIR"
echo ""
print_info "Next Steps:"
echo "  1. Configure API keys:"
echo "     nano $MCP_DIR/.env"
echo ""
echo "  2. Review the implementation guide:"
echo "     cat ~/singularity/MCP_ARCHITECTURE_DESIGN.md"
echo ""
echo "  3. Copy implementation code from the guide (sections 7.1-7.5)"
echo ""
echo "  4. Build and test:"
echo "     cd $MCP_DIR"
echo "     npm run build"
echo "     npm start"
echo ""
echo "  5. Configure VSCode or Claude Desktop integration"
echo ""
print_success "Setup complete!"
echo ""
