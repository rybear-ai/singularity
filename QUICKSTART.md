# Multi-AI MCP Server - Quick Start Guide

This guide will help you get the Multi-AI MCP Server up and running in minutes.

## Prerequisites

- **Node.js**: v20.x or higher
- **npm**: v10.x or higher
- **API Keys**: At least one AI service API key (Claude, OpenAI, or Gemini)

## Step-by-Step Setup

### 1. Install Dependencies

```bash
npm install
```

This will install all required packages including:
- MCP SDK
- AI provider SDKs (Anthropic, OpenAI, Google AI)
- Supporting libraries

### 2. Configure Environment

```bash
# Copy the example environment file
cp .env.example .env

# Edit .env with your favorite editor
nano .env  # or vim, code, etc.
```

**Minimum required configuration** - add at least one API key:

```bash
# For Claude
ANTHROPIC_API_KEY=sk-ant-your-api-key-here

# OR for OpenAI
OPENAI_API_KEY=sk-your-openai-key-here

# OR for Gemini
GOOGLE_API_KEY=AIza-your-google-key-here
```

### 3. Build the Server

```bash
npm run build
```

This compiles TypeScript to JavaScript in the `dist/` directory.

### 4. Test the Server

```bash
# Run in development mode (with auto-reload)
npm run dev
```

The server will start in stdio mode, ready to accept MCP connections.

## Integration Options

### Option A: VSCode Integration

1. Create or edit `.vscode/settings.json`:

```json
{
  "mcp.servers": {
    "multi-ai": {
      "command": "node",
      "args": ["/absolute/path/to/singularity/dist/index.js"]
    }
  }
}
```

2. Reload VSCode
3. The MCP server will be available in your VSCode AI features

### Option B: Claude Desktop Integration

1. Find your Claude Desktop config file:
   - **macOS**: `~/Library/Application Support/Claude/claude_desktop_config.json`
   - **Windows**: `%APPDATA%\Claude\claude_desktop_config.json`

2. Add the server configuration:

```json
{
  "mcpServers": {
    "multi-ai": {
      "command": "node",
      "args": ["/absolute/path/to/singularity/dist/index.js"]
    }
  }
}
```

3. Restart Claude Desktop

### Option C: CLI Usage

For direct command-line usage:

```bash
# Start the server
npm start

# Or in development mode
npm run dev
```

## Verify Installation

### Test Provider Availability

Create a simple test script `test-connection.ts`:

```typescript
import { McpClient } from '@modelcontextprotocol/sdk/client/index.js';

const client = new McpClient({
  name: 'test-client',
  version: '1.0.0'
});

// Test the connection
async function test() {
  const result = await client.callTool('ai_chat', {
    message: 'Hello! Are you working?',
    provider: 'claude'
  });

  console.log('Response:', result);
}

test();
```

## Available Tools

Once running, your MCP server exposes these tools:

### `ai_chat`
Send a message to an AI provider.

```json
{
  "provider": "claude",
  "message": "Explain quantum computing",
  "stream": false
}
```

### `ai_multi_query`
Query multiple providers simultaneously.

```json
{
  "providers": ["claude", "openai", "gemini"],
  "message": "What is the capital of France?",
  "compareMode": "parallel"
}
```

### `ai_switch_provider`
Change the default AI provider.

```json
{
  "provider": "openai"
}
```

## Common Issues & Solutions

### Issue: "Provider initialization failed"

**Solution**: Check your API keys in `.env`

```bash
# Verify API key is set
echo $ANTHROPIC_API_KEY
```

### Issue: "Module not found"

**Solution**: Rebuild the project

```bash
npm run build
```

### Issue: "Permission denied" when running server

**Solution**: Make the built file executable

```bash
chmod +x dist/index.js
```

### Issue: Server starts but no providers available

**Solution**: Check `config/providers.json` - ensure at least one provider is `"enabled": true`

## Next Steps

1. **Explore Configuration**
   - Review `config/providers.json` to enable/disable providers
   - Adjust rate limits and provider settings

2. **Add More Providers**
   - Add API keys for additional providers in `.env`
   - Enable them in `config/providers.json`

3. **Read Full Documentation**
   - See `MCP_ARCHITECTURE_DESIGN.md` for detailed architecture
   - See `README.md` for full feature documentation

4. **Development**
   - Add custom providers in `src/providers/`
   - Create custom tools in `src/tools/`
   - Extend functionality as needed

## Getting Help

- **Architecture**: See `MCP_ARCHITECTURE_DESIGN.md`
- **Full README**: See `README.md`
- **MCP Protocol**: https://modelcontextprotocol.io/
- **TypeScript SDK**: https://github.com/modelcontextprotocol/typescript-sdk

## Development Workflow

```bash
# Make changes to src/
# ...

# The dev server will auto-reload
npm run dev

# Or manually rebuild and test
npm run build
npm start
```

## Success Checklist

- [ ] Dependencies installed (`npm install`)
- [ ] Environment configured (`.env` created with API keys)
- [ ] Project built (`npm run build`)
- [ ] Server starts without errors
- [ ] At least one provider initialized
- [ ] Integration configured (VSCode or Claude Desktop)
- [ ] Test query successful

Congratulations! Your Multi-AI MCP Server is ready to use. 🎉
