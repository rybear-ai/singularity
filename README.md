# Multi-AI MCP Server

A production-ready Model Context Protocol (MCP) server that unifies multiple AI services (Claude, OpenAI, Gemini, ElevenLabs, Suno) into a single, extensible framework with seamless context sharing.

## Features

- **Unified AI Interface**: Access multiple AI providers through a single MCP server
- **Context Continuity**: Share conversation context across different AI services
- **Extensible Architecture**: Plugin-based system for easy addition of new providers
- **Multiple Transports**: Support for stdio, HTTP, and Server-Sent Events (SSE)
- **Production-Ready**: Comprehensive error handling, logging, and monitoring
- **VSCode & CLI Integration**: Works seamlessly with VSCode and command-line tools

## Supported AI Providers

- **Anthropic Claude**: Chat, function calling, vision, streaming
- **OpenAI GPT**: Chat, function calling, vision, embeddings, streaming
- **Google Gemini**: Chat, vision, streaming
- **ElevenLabs**: Text-to-speech, voice cloning
- **Suno**: Music generation

## Quick Start

### Prerequisites

- Node.js 20.x or higher
- API keys for the AI services you want to use

### Installation

```bash
# Clone the repository
git clone <repository-url>
cd multi-ai-mcp-server

# Install dependencies
npm install

# Setup environment
cp .env.example .env
# Edit .env and add your API keys

# Build the project
npm run build
```

### Configuration

1. Copy `.env.example` to `.env`
2. Add your API keys for the providers you want to use
3. Configure provider settings in `config/providers.json`

### Running the Server

```bash
# Development mode with auto-reload
npm run dev

# Production mode
npm start

# Run tests
npm test
```

## Usage

### VSCode Integration

Add to your VSCode settings (`.vscode/settings.json`):

```json
{
  "mcp.servers": {
    "multi-ai": {
      "command": "node",
      "args": ["/absolute/path/to/multi-ai-mcp-server/dist/index.js"],
      "env": {
        "NODE_ENV": "production"
      }
    }
  }
}
```

### Claude Desktop Integration

Add to `~/Library/Application Support/Claude/claude_desktop_config.json` (macOS) or `%APPDATA%\Claude\claude_desktop_config.json` (Windows):

```json
{
  "mcpServers": {
    "multi-ai": {
      "command": "node",
      "args": ["/path/to/multi-ai-mcp-server/dist/index.js"],
      "env": {
        "ANTHROPIC_API_KEY": "your-key-here"
      }
    }
  }
}
```

## Available Tools

### `ai_chat`
Chat with a specific AI provider.

**Parameters:**
- `provider` (optional): Provider ID (claude, openai, gemini)
- `message`: Message to send
- `stream` (optional): Enable streaming
- `context` (optional): Context ID to use

### `ai_multi_query`
Query multiple AI providers simultaneously and compare responses.

**Parameters:**
- `providers`: Array of provider IDs
- `message`: Message to send
- `compareMode`: 'parallel' or 'sequential'

### `ai_switch_provider`
Change the default AI provider.

**Parameters:**
- `provider`: Provider ID to set as default

### `audio_generate`
Generate speech from text using ElevenLabs.

**Parameters:**
- `text`: Text to convert to speech
- `voice` (optional): Voice ID
- `outputPath` (optional): Output file path

## Architecture

The server follows a layered architecture:

```
┌─────────────────────────────────────┐
│      MCP Host Layer                 │
│  (VSCode, Claude CLI, Custom Apps)  │
└─────────────┬───────────────────────┘
              │ MCP Protocol
┌─────────────▼───────────────────────┐
│      MCP Server Core                │
│  - Protocol Handler                 │
│  - Context Coordinator              │
│  - Provider Registry                │
└─────────────┬───────────────────────┘
              │
┌─────────────▼───────────────────────┐
│      AI Provider Plugins            │
│  Claude | OpenAI | Gemini | etc.    │
└─────────────────────────────────────┘
```

See [MCP_ARCHITECTURE_DESIGN.md](./MCP_ARCHITECTURE_DESIGN.md) for detailed architecture documentation.

## Development

### Project Structure

```
multi-ai-mcp-server/
├── src/
│   ├── core/          # Core MCP functionality
│   ├── providers/     # AI provider plugins
│   ├── resources/     # Resource management
│   ├── tools/         # MCP tools
│   └── utils/         # Utilities
├── config/            # Configuration files
├── tests/             # Test files
└── docs/              # Documentation
```

### Adding a New Provider

1. Create a new provider class extending `BaseAIProvider`
2. Implement required methods: `initialize()`, `shutdown()`, `chat()`, `healthCheck()`
3. Register the provider in `ProviderRegistry`
4. Add configuration to `config/providers.json`

Example:

```typescript
import { BaseAIProvider } from './base/provider.js';

export class NewProvider extends BaseAIProvider {
  async initialize(): Promise<void> {
    // Setup API client
  }

  async chat(request, context): Promise<ChatResponse> {
    // Implement chat logic
  }

  async healthCheck(): Promise<HealthStatus> {
    // Check provider health
  }
}
```

### Running Tests

```bash
# Run all tests
npm test

# Run with coverage
npm run test:coverage

# Run in watch mode
npm run test:watch
```

## Docker Deployment

```bash
# Build image
docker build -t multi-ai-mcp-server .

# Run container
docker run -d \
  --name mcp-server \
  -p 3000:3000 \
  --env-file .env \
  multi-ai-mcp-server

# Using docker-compose
docker-compose up -d
```

## Monitoring

The server exposes metrics at `http://localhost:9090/metrics` (when enabled).

Key metrics:
- Request counts by provider
- Response latencies
- Error rates
- Active contexts

## Security

- **API Keys**: Stored in environment variables, never committed
- **Rate Limiting**: Configurable per-provider and globally
- **Input Validation**: All inputs validated with Zod schemas
- **Error Handling**: Comprehensive error handling with detailed logging

## Troubleshooting

### Common Issues

1. **Provider initialization fails**
   - Check API keys in `.env`
   - Verify network connectivity
   - Check provider status pages

2. **Context not persisting**
   - Ensure `CONTEXT_STORAGE_PATH` directory exists
   - Check disk permissions

3. **Rate limit errors**
   - Adjust rate limits in configuration
   - Check provider quota limits

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests
5. Submit a pull request

## License

MIT

## Resources

- [MCP Documentation](https://modelcontextprotocol.io/)
- [MCP TypeScript SDK](https://github.com/modelcontextprotocol/typescript-sdk)
- [Architecture Design Doc](./MCP_ARCHITECTURE_DESIGN.md)

## Support

For issues and questions:
- GitHub Issues: <repository-issues-url>
- Documentation: [MCP_ARCHITECTURE_DESIGN.md](./MCP_ARCHITECTURE_DESIGN.md)
