# Multi-AI MCP Server Architecture Design

**Version:** 1.0.0
**Date:** November 2025
**Author:** Claude Code Architecture Team

---

## Table of Contents

1. [Executive Summary](#executive-summary)
2. [Architecture Overview](#architecture-overview)
3. [Technology Stack](#technology-stack)
4. [System Components](#system-components)
5. [File Structure](#file-structure)
6. [Configuration Schema](#configuration-schema)
7. [Implementation Examples](#implementation-examples)
8. [Security & Error Handling](#security--error-handling)
9. [Deployment Strategies](#deployment-strategies)
10. [Testing Strategy](#testing-strategy)
11. [References](#references)

---

## Executive Summary

This document presents a production-ready Model Context Protocol (MCP) server architecture designed to unify multiple AI services (Claude, OpenAI, Gemini, ElevenLabs, Suno, etc.) into a single, extensible framework. The architecture emphasizes:

- **Seamless Context Sharing**: Unified context management across all AI providers
- **Extensibility**: Plugin-based architecture for easy addition of new AI services
- **Production-Ready**: Comprehensive error handling, logging, and monitoring
- **Developer Experience**: Clean API design for both CLI and VSCode integration
- **Performance**: Efficient resource management and connection pooling

---

## Architecture Overview

### High-Level Architecture Diagram

```
┌─────────────────────────────────────────────────────────────────┐
│                         MCP HOST LAYER                          │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐         │
│  │  VSCode IDE  │  │  Claude CLI  │  │ Custom Apps  │         │
│  └──────┬───────┘  └──────┬───────┘  └──────┬───────┘         │
└─────────┼──────────────────┼──────────────────┼────────────────┘
          │                  │                  │
          └──────────────────┼──────────────────┘
                             │ MCP Protocol (JSON-RPC 2.0)
┌────────────────────────────┼────────────────────────────────────┐
│                   MCP SERVER CORE LAYER                         │
│                             │                                    │
│  ┌──────────────────────────▼─────────────────────────────┐    │
│  │           MCP Server Gateway (Hub)                      │    │
│  │  ┌─────────────────────────────────────────────────┐   │    │
│  │  │  - Protocol Handler (JSON-RPC)                   │   │    │
│  │  │  - Transport Manager (stdio/HTTP/SSE)            │   │    │
│  │  │  - Context Coordinator                           │   │    │
│  │  │  - Session Manager                               │   │    │
│  │  │  - Error Handler & Logger                        │   │    │
│  │  └─────────────────────────────────────────────────┘   │    │
│  └──────────────────────────┬─────────────────────────────┘    │
│                             │                                    │
│  ┌──────────────────────────▼─────────────────────────────┐    │
│  │           Provider Abstraction Layer                    │    │
│  │  ┌──────────┐  ┌──────────┐  ┌──────────┐            │    │
│  │  │ AI Router│  │ Context  │  │ Resource │            │    │
│  │  │ Manager  │  │ Merger   │  │ Manager  │            │    │
│  │  └──────────┘  └──────────┘  └──────────┘            │    │
│  └────────────────────────────────────────────────────────┘    │
└─────────────────────────────┼──────────────────────────────────┘
                              │
┌─────────────────────────────┼──────────────────────────────────┐
│                 AI PROVIDER PLUGINS LAYER                       │
│  ┌──────────────┬───────────┼───────────┬───────────┬────────┐ │
│  │              │           │           │           │        │ │
│  ▼              ▼           ▼           ▼           ▼        ▼ │
│ ┌──────┐  ┌────────┐  ┌────────┐  ┌────────┐  ┌────────┐ ... │
│ │Claude│  │OpenAI/ │  │ Gemini │  │Eleven  │  │ Suno   │     │
│ │Plugin│  │ GPT    │  │ Plugin │  │ Labs   │  │ Plugin │     │
│ │      │  │ Plugin │  │        │  │ Plugin │  │        │     │
│ └──┬───┘  └───┬────┘  └───┬────┘  └───┬────┘  └───┬────┘     │
└────┼──────────┼───────────┼───────────┼───────────┼───────────┘
     │          │           │           │           │
     │          │           │           │           │
┌────┼──────────┼───────────┼───────────┼───────────┼───────────┐
│    ▼          ▼           ▼           ▼           ▼           │
│           EXTERNAL AI SERVICE APIs                             │
│  Anthropic  OpenAI   Google AI  ElevenLabs   Suno API         │
└────────────────────────────────────────────────────────────────┘
```

### Core Architecture Principles

1. **Separation of Concerns**: Clear boundaries between transport, protocol, and business logic
2. **Plugin Architecture**: Each AI provider is a self-contained plugin
3. **Context Continuity**: Shared context state across all providers
4. **Fail-Safe Design**: Graceful degradation and comprehensive error recovery
5. **Observability**: Built-in logging, metrics, and tracing

### Communication Flow

```
Client Request → Transport Layer → Protocol Handler → Context Manager
→ Provider Router → AI Plugin → External API → Response Pipeline
→ Context Update → Client Response
```

---

## Technology Stack

### Recommended: TypeScript/Node.js

**Primary Choice** for the following reasons:

- **Official SDK Support**: `@modelcontextprotocol/sdk` is officially maintained by Anthropic
- **Type Safety**: TypeScript ensures compile-time type checking
- **Ecosystem**: Rich npm ecosystem for AI service integrations
- **Performance**: V8 engine with async/await for concurrent operations
- **IDE Support**: Excellent VSCode integration

### Tech Stack Components

```yaml
Core:
  - Runtime: Node.js v20+ (LTS)
  - Language: TypeScript 5.3+
  - MCP SDK: @modelcontextprotocol/sdk
  - Validation: Zod v3.25+

AI Provider SDKs:
  - Anthropic: @anthropic-ai/sdk
  - OpenAI: openai
  - Google AI: @google/generative-ai
  - ElevenLabs: elevenlabs-node
  - Custom API: axios/fetch

Infrastructure:
  - HTTP Server: Express.js or Fastify
  - WebSocket: ws (for real-time streaming)
  - Configuration: dotenv, config
  - Logging: Winston or Pino
  - Monitoring: OpenTelemetry

Development:
  - Build Tool: tsup or esbuild
  - Testing: Vitest or Jest
  - Linting: ESLint + Prettier
  - Git Hooks: Husky + lint-staged
```

### Alternative: Python Stack

For teams preferring Python:

```yaml
Core:
  - Runtime: Python 3.11+
  - MCP SDK: mcp (official Python SDK)
  - Framework: FastAPI or aiohttp
  - Validation: Pydantic v2

AI SDKs:
  - Anthropic: anthropic
  - OpenAI: openai
  - Google: google-generativeai
  - Audio: elevenlabs, suno-ai
```

---

## System Components

### 1. MCP Server Core

**Responsibilities:**
- Handle MCP protocol (JSON-RPC 2.0)
- Manage multiple transport mechanisms (stdio, HTTP, SSE)
- Session lifecycle management
- Request routing and orchestration

### 2. Context Coordinator

**Responsibilities:**
- Maintain shared context across providers
- Merge conversation history from multiple AI services
- Context window management and optimization
- State persistence and recovery

**Context Structure:**
```typescript
interface UnifiedContext {
  sessionId: string;
  createdAt: Date;
  lastUpdated: Date;

  // Conversation history
  messages: Message[];

  // Provider-specific contexts
  providerContexts: Map<string, ProviderContext>;

  // Shared resources
  resources: Resource[];

  // User preferences
  settings: UserSettings;

  // Metadata
  metadata: Record<string, any>;
}
```

### 3. Provider Plugin System

**Plugin Interface:**
```typescript
interface AIProvider {
  // Metadata
  name: string;
  version: string;
  capabilities: Capability[];

  // Lifecycle
  initialize(config: ProviderConfig): Promise<void>;
  shutdown(): Promise<void>;

  // Core functionality
  chat(request: ChatRequest, context: Context): Promise<ChatResponse>;
  stream(request: ChatRequest, context: Context): AsyncIterator<ChatChunk>;

  // Optional features
  embeddings?(input: string[]): Promise<number[][]>;
  images?(prompt: string): Promise<ImageResult>;
  audio?(input: AudioInput): Promise<AudioOutput>;

  // Health check
  healthCheck(): Promise<HealthStatus>;
}
```

### 4. Transport Manager

Supports multiple transport modes:
- **stdio**: For local CLI usage
- **HTTP**: For remote access
- **Server-Sent Events (SSE)**: For streaming responses
- **WebSocket**: For bidirectional real-time communication

### 5. Resource Manager

Manages shared resources across providers:
- File system access
- Database connections
- API credentials
- Cached embeddings
- Conversation history

---

## File Structure

```
multi-ai-mcp-server/
├── .github/
│   └── workflows/
│       ├── ci.yml
│       └── release.yml
│
├── src/
│   ├── index.ts                    # Main entry point
│   ├── server.ts                   # MCP Server initialization
│   │
│   ├── core/                       # Core MCP functionality
│   │   ├── protocol/
│   │   │   ├── handler.ts          # JSON-RPC protocol handler
│   │   │   ├── types.ts            # MCP protocol types
│   │   │   └── validator.ts        # Request/response validation
│   │   │
│   │   ├── transport/
│   │   │   ├── stdio.ts            # stdio transport
│   │   │   ├── http.ts             # HTTP transport
│   │   │   ├── sse.ts              # Server-Sent Events
│   │   │   └── base.ts             # Transport interface
│   │   │
│   │   ├── context/
│   │   │   ├── coordinator.ts      # Context management
│   │   │   ├── merger.ts           # Context merging logic
│   │   │   ├── storage.ts          # Context persistence
│   │   │   └── types.ts            # Context types
│   │   │
│   │   └── session/
│   │       ├── manager.ts          # Session lifecycle
│   │       └── store.ts            # Session storage
│   │
│   ├── providers/                  # AI Provider plugins
│   │   ├── base/
│   │   │   ├── provider.ts         # Base provider interface
│   │   │   ├── config.ts           # Provider config types
│   │   │   └── errors.ts           # Provider-specific errors
│   │   │
│   │   ├── claude/
│   │   │   ├── index.ts            # Claude provider
│   │   │   ├── client.ts           # Anthropic API client
│   │   │   ├── tools.ts            # Claude-specific tools
│   │   │   └── config.ts           # Claude configuration
│   │   │
│   │   ├── openai/
│   │   │   ├── index.ts            # OpenAI/GPT provider
│   │   │   ├── client.ts           # OpenAI API client
│   │   │   ├── tools.ts            # GPT-specific tools
│   │   │   └── config.ts           # OpenAI configuration
│   │   │
│   │   ├── gemini/
│   │   │   ├── index.ts            # Gemini provider
│   │   │   ├── client.ts           # Google AI client
│   │   │   └── config.ts           # Gemini configuration
│   │   │
│   │   ├── elevenlabs/
│   │   │   ├── index.ts            # ElevenLabs provider
│   │   │   ├── client.ts           # ElevenLabs client
│   │   │   └── config.ts           # Audio configuration
│   │   │
│   │   ├── suno/
│   │   │   ├── index.ts            # Suno provider
│   │   │   ├── client.ts           # Suno API client
│   │   │   └── config.ts           # Music gen config
│   │   │
│   │   └── registry.ts             # Provider registry
│   │
│   ├── resources/                  # Resource management
│   │   ├── manager.ts              # Resource lifecycle
│   │   ├── templates.ts            # Resource templates
│   │   └── types.ts                # Resource types
│   │
│   ├── tools/                      # MCP Tools
│   │   ├── registry.ts             # Tool registration
│   │   ├── executor.ts             # Tool execution engine
│   │   └── builtin/                # Built-in tools
│   │       ├── provider-switch.ts  # Switch AI provider
│   │       ├── context-search.ts   # Search context
│   │       └── multi-query.ts      # Query multiple AIs
│   │
│   ├── middleware/                 # Server middleware
│   │   ├── auth.ts                 # Authentication
│   │   ├── ratelimit.ts            # Rate limiting
│   │   ├── logging.ts              # Request logging
│   │   └── metrics.ts              # Metrics collection
│   │
│   └── utils/                      # Utilities
│       ├── logger.ts               # Logging utility
│       ├── errors.ts               # Error definitions
│       ├── config.ts               # Configuration loader
│       └── retry.ts                # Retry logic
│
├── config/                         # Configuration files
│   ├── default.json                # Default config
│   ├── development.json            # Dev environment
│   ├── production.json             # Prod environment
│   └── providers.schema.json       # Provider config schema
│
├── scripts/                        # Utility scripts
│   ├── setup.sh                    # Initial setup
│   ├── dev.ts                      # Development server
│   └── build.ts                    # Build script
│
├── tests/                          # Test files
│   ├── unit/
│   ├── integration/
│   └── e2e/
│
├── docs/                           # Documentation
│   ├── architecture.md
│   ├── providers.md
│   └── api.md
│
├── .env.example                    # Environment variables template
├── .gitignore
├── package.json
├── tsconfig.json
├── vitest.config.ts
├── eslint.config.js
└── README.md
```

---

## Configuration Schema

### Main Server Configuration

**`config/default.json`**

```json
{
  "server": {
    "name": "multi-ai-mcp-server",
    "version": "1.0.0",
    "description": "Unified MCP server for multiple AI providers"
  },

  "transport": {
    "mode": "stdio",
    "http": {
      "enabled": false,
      "port": 3000,
      "host": "localhost",
      "cors": {
        "enabled": true,
        "origins": ["http://localhost:*"]
      }
    },
    "sse": {
      "enabled": false,
      "keepAliveInterval": 30000
    }
  },

  "context": {
    "maxHistoryLength": 100,
    "persistToDisk": true,
    "storagePath": "./data/contexts",
    "compressionEnabled": true,
    "ttl": 86400000
  },

  "session": {
    "timeout": 3600000,
    "cleanupInterval": 300000
  },

  "logging": {
    "level": "info",
    "format": "json",
    "outputs": ["console", "file"],
    "filePath": "./logs/mcp-server.log",
    "rotation": {
      "maxSize": "10m",
      "maxFiles": 5
    }
  },

  "monitoring": {
    "enabled": true,
    "metrics": {
      "enabled": true,
      "port": 9090
    },
    "tracing": {
      "enabled": false,
      "endpoint": "http://localhost:4318"
    }
  },

  "security": {
    "rateLimit": {
      "enabled": true,
      "maxRequests": 100,
      "windowMs": 60000
    },
    "authentication": {
      "enabled": false,
      "type": "bearer"
    }
  }
}
```

### Provider Configuration

**`.env`**

```bash
# Server Configuration
NODE_ENV=development
LOG_LEVEL=info

# Anthropic Claude
ANTHROPIC_API_KEY=sk-ant-xxx
ANTHROPIC_MODEL=claude-sonnet-4-5-20250929
ANTHROPIC_MAX_TOKENS=4096

# OpenAI
OPENAI_API_KEY=sk-xxx
OPENAI_MODEL=gpt-4-turbo-preview
OPENAI_ORG_ID=org-xxx

# Google Gemini
GOOGLE_API_KEY=AIzaxxx
GEMINI_MODEL=gemini-2.0-flash-exp

# ElevenLabs
ELEVENLABS_API_KEY=xxx
ELEVENLABS_VOICE_ID=21m00Tcm4TlvDq8ikWAM

# Suno
SUNO_API_KEY=xxx
SUNO_BASE_URL=https://api.suno.ai

# Context Storage
CONTEXT_STORAGE_PATH=./data/contexts
CONTEXT_ENCRYPTION_KEY=xxx
```

**`config/providers.json`**

```json
{
  "providers": [
    {
      "id": "claude",
      "name": "Anthropic Claude",
      "enabled": true,
      "type": "chat",
      "priority": 1,
      "config": {
        "apiKeyEnv": "ANTHROPIC_API_KEY",
        "model": "claude-sonnet-4-5-20250929",
        "maxTokens": 4096,
        "temperature": 0.7,
        "streaming": true
      },
      "capabilities": [
        "chat",
        "function-calling",
        "vision",
        "streaming"
      ],
      "rateLimit": {
        "requestsPerMinute": 50,
        "tokensPerMinute": 100000
      }
    },
    {
      "id": "openai",
      "name": "OpenAI GPT",
      "enabled": true,
      "type": "chat",
      "priority": 2,
      "config": {
        "apiKeyEnv": "OPENAI_API_KEY",
        "model": "gpt-4-turbo-preview",
        "maxTokens": 4096,
        "temperature": 0.7,
        "streaming": true
      },
      "capabilities": [
        "chat",
        "function-calling",
        "vision",
        "streaming",
        "embeddings"
      ],
      "rateLimit": {
        "requestsPerMinute": 60,
        "tokensPerMinute": 150000
      }
    },
    {
      "id": "gemini",
      "name": "Google Gemini",
      "enabled": true,
      "type": "chat",
      "priority": 3,
      "config": {
        "apiKeyEnv": "GOOGLE_API_KEY",
        "model": "gemini-2.0-flash-exp",
        "maxTokens": 8192,
        "temperature": 0.7
      },
      "capabilities": [
        "chat",
        "vision",
        "streaming"
      ],
      "rateLimit": {
        "requestsPerMinute": 60
      }
    },
    {
      "id": "elevenlabs",
      "name": "ElevenLabs TTS",
      "enabled": true,
      "type": "audio",
      "priority": 1,
      "config": {
        "apiKeyEnv": "ELEVENLABS_API_KEY",
        "voiceId": "21m00Tcm4TlvDq8ikWAM",
        "modelId": "eleven_turbo_v2",
        "stability": 0.5,
        "similarityBoost": 0.5
      },
      "capabilities": [
        "text-to-speech",
        "voice-cloning"
      ],
      "rateLimit": {
        "requestsPerMinute": 20
      }
    },
    {
      "id": "suno",
      "name": "Suno Music",
      "enabled": true,
      "type": "audio",
      "priority": 1,
      "config": {
        "apiKeyEnv": "SUNO_API_KEY",
        "baseUrl": "https://api.suno.ai",
        "defaultDuration": 30
      },
      "capabilities": [
        "music-generation",
        "audio-generation"
      ],
      "rateLimit": {
        "requestsPerMinute": 10
      }
    }
  ],

  "routing": {
    "defaultProvider": "claude",
    "fallbackChain": ["claude", "openai", "gemini"],
    "taskRouting": {
      "chat": ["claude", "openai", "gemini"],
      "code": ["claude", "openai"],
      "creative": ["gemini", "claude"],
      "audio": ["elevenlabs"],
      "music": ["suno"]
    }
  }
}
```

---

## Implementation Examples

### 1. Main Server Entry Point

**`src/index.ts`**

```typescript
#!/usr/bin/env node

import { MultiAIMCPServer } from './server.js';
import { loadConfig } from './utils/config.js';
import { setupLogger } from './utils/logger.js';
import { StdioTransport } from './core/transport/stdio.js';
import { HttpTransport } from './core/transport/http.js';

async function main() {
  // Load configuration
  const config = await loadConfig();

  // Setup logging
  const logger = setupLogger(config.logging);

  try {
    // Initialize MCP server
    const server = new MultiAIMCPServer({
      name: config.server.name,
      version: config.server.version,
      logger
    });

    // Initialize providers
    await server.initializeProviders(config.providers);

    // Setup transport
    const transport = config.transport.mode === 'stdio'
      ? new StdioTransport()
      : new HttpTransport(config.transport.http);

    // Connect server to transport
    await server.connect(transport);

    logger.info('MCP Server started successfully', {
      mode: config.transport.mode,
      providers: server.getProviderNames()
    });

    // Graceful shutdown
    process.on('SIGINT', async () => {
      logger.info('Shutting down MCP server...');
      await server.shutdown();
      process.exit(0);
    });

  } catch (error) {
    logger.error('Failed to start MCP server', { error });
    process.exit(1);
  }
}

main();
```

### 2. MCP Server Core

**`src/server.ts`**

```typescript
import { McpServer } from '@modelcontextprotocol/sdk/server/mcp.js';
import { z } from 'zod';
import { ProviderRegistry } from './providers/registry.js';
import { ContextCoordinator } from './core/context/coordinator.js';
import { ToolRegistry } from './tools/registry.js';
import { ResourceManager } from './resources/manager.js';
import { Logger } from './utils/logger.js';

export interface ServerConfig {
  name: string;
  version: string;
  logger: Logger;
}

export class MultiAIMCPServer {
  private mcpServer: McpServer;
  private providerRegistry: ProviderRegistry;
  private contextCoordinator: ContextCoordinator;
  private toolRegistry: ToolRegistry;
  private resourceManager: ResourceManager;
  private logger: Logger;

  constructor(config: ServerConfig) {
    this.logger = config.logger;

    // Initialize MCP server
    this.mcpServer = new McpServer({
      name: config.name,
      version: config.version
    });

    // Initialize components
    this.providerRegistry = new ProviderRegistry(this.logger);
    this.contextCoordinator = new ContextCoordinator(this.logger);
    this.toolRegistry = new ToolRegistry(this.logger);
    this.resourceManager = new ResourceManager(this.logger);

    // Register handlers
    this.registerTools();
    this.registerResources();
    this.registerPrompts();
  }

  async initializeProviders(providersConfig: any[]): Promise<void> {
    this.logger.info('Initializing AI providers...');

    for (const providerConfig of providersConfig) {
      if (!providerConfig.enabled) continue;

      try {
        await this.providerRegistry.register(providerConfig);
        this.logger.info(`Provider initialized: ${providerConfig.name}`);
      } catch (error) {
        this.logger.error(`Failed to initialize provider: ${providerConfig.name}`, { error });
      }
    }
  }

  private registerTools(): void {
    // Tool: Chat with specific provider
    this.mcpServer.registerTool(
      'ai_chat',
      {
        title: 'Chat with AI Provider',
        description: 'Send a message to a specific AI provider',
        inputSchema: {
          provider: z.string().optional().describe('Provider ID (claude, openai, gemini). Defaults to configured default.'),
          message: z.string().describe('Message to send to the AI'),
          stream: z.boolean().optional().describe('Enable streaming response'),
          context: z.string().optional().describe('Context ID to use')
        },
        outputSchema: {
          response: z.string(),
          provider: z.string(),
          metadata: z.record(z.any()).optional()
        }
      },
      async ({ provider, message, stream = false, context }) => {
        try {
          const selectedProvider = provider || this.providerRegistry.getDefaultProvider();
          const aiProvider = this.providerRegistry.get(selectedProvider);

          if (!aiProvider) {
            throw new Error(`Provider not found: ${selectedProvider}`);
          }

          // Get or create context
          const ctx = context
            ? this.contextCoordinator.getContext(context)
            : this.contextCoordinator.createContext();

          // Execute chat
          const response = await aiProvider.chat(
            { message, stream },
            ctx
          );

          // Update context
          this.contextCoordinator.updateContext(ctx.sessionId, {
            messages: [
              { role: 'user', content: message },
              { role: 'assistant', content: response.content }
            ]
          });

          return {
            content: [{
              type: 'text',
              text: response.content
            }],
            structuredContent: {
              response: response.content,
              provider: selectedProvider,
              metadata: response.metadata
            }
          };
        } catch (error) {
          this.logger.error('Chat tool error', { error, provider, message });
          throw error;
        }
      }
    );

    // Tool: Multi-provider query
    this.mcpServer.registerTool(
      'ai_multi_query',
      {
        title: 'Query Multiple AI Providers',
        description: 'Send the same query to multiple providers and compare responses',
        inputSchema: {
          providers: z.array(z.string()).describe('List of provider IDs'),
          message: z.string().describe('Message to send'),
          compareMode: z.enum(['parallel', 'sequential']).optional()
        },
        outputSchema: {
          responses: z.array(z.object({
            provider: z.string(),
            response: z.string(),
            metadata: z.record(z.any()).optional()
          }))
        }
      },
      async ({ providers, message, compareMode = 'parallel' }) => {
        const responses = [];

        if (compareMode === 'parallel') {
          // Execute in parallel
          const results = await Promise.allSettled(
            providers.map(async (providerId) => {
              const provider = this.providerRegistry.get(providerId);
              const ctx = this.contextCoordinator.createContext();
              return {
                provider: providerId,
                ...(await provider.chat({ message }, ctx))
              };
            })
          );

          for (const result of results) {
            if (result.status === 'fulfilled') {
              responses.push(result.value);
            }
          }
        } else {
          // Execute sequentially
          for (const providerId of providers) {
            try {
              const provider = this.providerRegistry.get(providerId);
              const ctx = this.contextCoordinator.createContext();
              const response = await provider.chat({ message }, ctx);
              responses.push({ provider: providerId, ...response });
            } catch (error) {
              this.logger.error(`Provider ${providerId} failed`, { error });
            }
          }
        }

        return {
          content: [{
            type: 'text',
            text: JSON.stringify(responses, null, 2)
          }],
          structuredContent: { responses }
        };
      }
    );

    // Tool: Switch default provider
    this.mcpServer.registerTool(
      'ai_switch_provider',
      {
        title: 'Switch Default Provider',
        description: 'Change the default AI provider',
        inputSchema: {
          provider: z.string().describe('Provider ID to set as default')
        },
        outputSchema: {
          success: z.boolean(),
          newDefault: z.string()
        }
      },
      async ({ provider }) => {
        this.providerRegistry.setDefaultProvider(provider);

        return {
          content: [{
            type: 'text',
            text: `Default provider switched to: ${provider}`
          }],
          structuredContent: {
            success: true,
            newDefault: provider
          }
        };
      }
    );

    // Tool: Generate audio (ElevenLabs)
    this.mcpServer.registerTool(
      'audio_generate',
      {
        title: 'Generate Audio',
        description: 'Convert text to speech using ElevenLabs',
        inputSchema: {
          text: z.string().describe('Text to convert to speech'),
          voice: z.string().optional().describe('Voice ID'),
          outputPath: z.string().optional().describe('Output file path')
        },
        outputSchema: {
          audioUrl: z.string(),
          duration: z.number().optional()
        }
      },
      async ({ text, voice, outputPath }) => {
        const provider = this.providerRegistry.get('elevenlabs');

        if (!provider) {
          throw new Error('ElevenLabs provider not available');
        }

        const result = await provider.audio({
          text,
          voice,
          outputPath
        });

        return {
          content: [{
            type: 'text',
            text: `Audio generated: ${result.audioUrl}`
          }],
          structuredContent: result
        };
      }
    );
  }

  private registerResources(): void {
    // Resource: List available providers
    this.mcpServer.registerResource(
      'providers://list',
      {
        name: 'Available AI Providers',
        description: 'List all configured and enabled AI providers',
        mimeType: 'application/json'
      },
      async () => {
        const providers = this.providerRegistry.listProviders();

        return {
          contents: [{
            uri: 'providers://list',
            mimeType: 'application/json',
            text: JSON.stringify(providers, null, 2)
          }]
        };
      }
    );

    // Resource: Context history
    this.mcpServer.registerResource(
      'context://{contextId}',
      {
        name: 'Context History',
        description: 'Retrieve conversation context by ID',
        mimeType: 'application/json'
      },
      async (uri: string) => {
        const contextId = uri.split('/').pop();
        const context = this.contextCoordinator.getContext(contextId!);

        return {
          contents: [{
            uri,
            mimeType: 'application/json',
            text: JSON.stringify(context, null, 2)
          }]
        };
      }
    );
  }

  private registerPrompts(): void {
    // Prompt: Compare AI responses
    this.mcpServer.registerPrompt(
      'compare_ai_responses',
      {
        name: 'Compare AI Responses',
        description: 'Compare how different AI providers respond to the same prompt',
        arguments: [
          {
            name: 'question',
            description: 'Question to ask all providers',
            required: true
          },
          {
            name: 'providers',
            description: 'Comma-separated list of providers',
            required: false
          }
        ]
      },
      async (args) => {
        const providers = args.providers
          ? args.providers.split(',')
          : ['claude', 'openai', 'gemini'];

        return {
          messages: [
            {
              role: 'user',
              content: {
                type: 'text',
                text: `Please query these AI providers: ${providers.join(', ')}\n\nQuestion: ${args.question}\n\nCompare their responses and analyze the differences.`
              }
            }
          ]
        };
      }
    );
  }

  async connect(transport: any): Promise<void> {
    await this.mcpServer.connect(transport);
  }

  async shutdown(): Promise<void> {
    await this.providerRegistry.shutdownAll();
    await this.contextCoordinator.saveAllContexts();
  }

  getProviderNames(): string[] {
    return this.providerRegistry.listProviders().map(p => p.name);
  }
}
```

### 3. Provider Base Interface

**`src/providers/base/provider.ts`**

```typescript
import { z } from 'zod';

export interface ProviderConfig {
  id: string;
  name: string;
  enabled: boolean;
  type: 'chat' | 'audio' | 'video' | 'image';
  priority: number;
  config: Record<string, any>;
  capabilities: string[];
  rateLimit?: {
    requestsPerMinute?: number;
    tokensPerMinute?: number;
  };
}

export interface Context {
  sessionId: string;
  messages: Message[];
  metadata: Record<string, any>;
}

export interface Message {
  role: 'user' | 'assistant' | 'system';
  content: string;
  timestamp?: Date;
}

export interface ChatRequest {
  message: string;
  stream?: boolean;
  systemPrompt?: string;
  maxTokens?: number;
  temperature?: number;
}

export interface ChatResponse {
  content: string;
  metadata?: {
    model?: string;
    tokensUsed?: number;
    finishReason?: string;
    latency?: number;
  };
}

export interface AudioInput {
  text: string;
  voice?: string;
  outputPath?: string;
}

export interface AudioOutput {
  audioUrl: string;
  duration?: number;
  format?: string;
}

export interface HealthStatus {
  healthy: boolean;
  latency?: number;
  error?: string;
}

export abstract class BaseAIProvider {
  protected config: ProviderConfig;
  protected initialized: boolean = false;

  constructor(config: ProviderConfig) {
    this.config = config;
  }

  abstract initialize(): Promise<void>;
  abstract shutdown(): Promise<void>;
  abstract chat(request: ChatRequest, context: Context): Promise<ChatResponse>;
  abstract healthCheck(): Promise<HealthStatus>;

  // Optional methods
  async stream?(request: ChatRequest, context: Context): AsyncIterator<string>;
  async embeddings?(input: string[]): Promise<number[][]>;
  async audio?(input: AudioInput): Promise<AudioOutput>;

  getId(): string {
    return this.config.id;
  }

  getName(): string {
    return this.config.name;
  }

  getCapabilities(): string[] {
    return this.config.capabilities;
  }

  hasCapability(capability: string): boolean {
    return this.config.capabilities.includes(capability);
  }

  isInitialized(): boolean {
    return this.initialized;
  }
}
```

### 4. Claude Provider Implementation

**`src/providers/claude/index.ts`**

```typescript
import Anthropic from '@anthropic-ai/sdk';
import { BaseAIProvider, ChatRequest, ChatResponse, Context, HealthStatus, ProviderConfig } from '../base/provider.js';
import { Logger } from '../../utils/logger.js';

export class ClaudeProvider extends BaseAIProvider {
  private client: Anthropic | null = null;
  private logger: Logger;

  constructor(config: ProviderConfig, logger: Logger) {
    super(config);
    this.logger = logger;
  }

  async initialize(): Promise<void> {
    const apiKey = process.env[this.config.config.apiKeyEnv];

    if (!apiKey) {
      throw new Error(`Missing API key: ${this.config.config.apiKeyEnv}`);
    }

    this.client = new Anthropic({
      apiKey
    });

    // Test connection
    await this.healthCheck();

    this.initialized = true;
    this.logger.info(`Claude provider initialized: ${this.config.config.model}`);
  }

  async shutdown(): Promise<void> {
    this.client = null;
    this.initialized = false;
  }

  async chat(request: ChatRequest, context: Context): Promise<ChatResponse> {
    if (!this.client) {
      throw new Error('Claude provider not initialized');
    }

    const startTime = Date.now();

    try {
      // Build messages from context
      const messages = [
        ...context.messages.map(m => ({
          role: m.role as 'user' | 'assistant',
          content: m.content
        })),
        {
          role: 'user' as const,
          content: request.message
        }
      ];

      const response = await this.client.messages.create({
        model: this.config.config.model,
        max_tokens: request.maxTokens || this.config.config.maxTokens,
        temperature: request.temperature ?? this.config.config.temperature,
        messages,
        system: request.systemPrompt
      });

      const latency = Date.now() - startTime;

      return {
        content: response.content[0].type === 'text'
          ? response.content[0].text
          : '',
        metadata: {
          model: response.model,
          tokensUsed: response.usage.input_tokens + response.usage.output_tokens,
          finishReason: response.stop_reason || undefined,
          latency
        }
      };
    } catch (error) {
      this.logger.error('Claude chat error', { error, request });
      throw error;
    }
  }

  async *stream(request: ChatRequest, context: Context): AsyncIterator<string> {
    if (!this.client) {
      throw new Error('Claude provider not initialized');
    }

    const messages = [
      ...context.messages.map(m => ({
        role: m.role as 'user' | 'assistant',
        content: m.content
      })),
      {
        role: 'user' as const,
        content: request.message
      }
    ];

    const stream = await this.client.messages.create({
      model: this.config.config.model,
      max_tokens: request.maxTokens || this.config.config.maxTokens,
      temperature: request.temperature ?? this.config.config.temperature,
      messages,
      system: request.systemPrompt,
      stream: true
    });

    for await (const event of stream) {
      if (event.type === 'content_block_delta' &&
          event.delta.type === 'text_delta') {
        yield event.delta.text;
      }
    }
  }

  async healthCheck(): Promise<HealthStatus> {
    if (!this.client) {
      return { healthy: false, error: 'Client not initialized' };
    }

    try {
      const startTime = Date.now();

      await this.client.messages.create({
        model: this.config.config.model,
        max_tokens: 10,
        messages: [{ role: 'user', content: 'ping' }]
      });

      const latency = Date.now() - startTime;

      return { healthy: true, latency };
    } catch (error) {
      return {
        healthy: false,
        error: error instanceof Error ? error.message : 'Unknown error'
      };
    }
  }
}
```

### 5. Provider Registry

**`src/providers/registry.ts`**

```typescript
import { BaseAIProvider, ProviderConfig } from './base/provider.js';
import { ClaudeProvider } from './claude/index.js';
import { OpenAIProvider } from './openai/index.js';
import { GeminiProvider } from './gemini/index.js';
import { ElevenLabsProvider } from './elevenlabs/index.js';
import { SunoProvider } from './suno/index.js';
import { Logger } from '../utils/logger.js';

export class ProviderRegistry {
  private providers: Map<string, BaseAIProvider> = new Map();
  private defaultProvider: string = 'claude';
  private logger: Logger;

  constructor(logger: Logger) {
    this.logger = logger;
  }

  async register(config: ProviderConfig): Promise<void> {
    let provider: BaseAIProvider;

    // Factory pattern for provider instantiation
    switch (config.id) {
      case 'claude':
        provider = new ClaudeProvider(config, this.logger);
        break;
      case 'openai':
        provider = new OpenAIProvider(config, this.logger);
        break;
      case 'gemini':
        provider = new GeminiProvider(config, this.logger);
        break;
      case 'elevenlabs':
        provider = new ElevenLabsProvider(config, this.logger);
        break;
      case 'suno':
        provider = new SunoProvider(config, this.logger);
        break;
      default:
        throw new Error(`Unknown provider type: ${config.id}`);
    }

    await provider.initialize();
    this.providers.set(config.id, provider);
  }

  get(providerId: string): BaseAIProvider {
    const provider = this.providers.get(providerId);

    if (!provider) {
      throw new Error(`Provider not found: ${providerId}`);
    }

    return provider;
  }

  getDefaultProvider(): string {
    return this.defaultProvider;
  }

  setDefaultProvider(providerId: string): void {
    if (!this.providers.has(providerId)) {
      throw new Error(`Cannot set default: provider not found: ${providerId}`);
    }

    this.defaultProvider = providerId;
  }

  listProviders(): Array<{ id: string; name: string; capabilities: string[] }> {
    return Array.from(this.providers.values()).map(provider => ({
      id: provider.getId(),
      name: provider.getName(),
      capabilities: provider.getCapabilities()
    }));
  }

  async shutdownAll(): Promise<void> {
    for (const provider of this.providers.values()) {
      try {
        await provider.shutdown();
      } catch (error) {
        this.logger.error(`Error shutting down provider: ${provider.getName()}`, { error });
      }
    }

    this.providers.clear();
  }
}
```

### 6. Context Coordinator

**`src/core/context/coordinator.ts`**

```typescript
import { v4 as uuidv4 } from 'uuid';
import { Logger } from '../../utils/logger.js';

export interface Message {
  role: 'user' | 'assistant' | 'system';
  content: string;
  timestamp: Date;
  provider?: string;
}

export interface UnifiedContext {
  sessionId: string;
  createdAt: Date;
  lastUpdated: Date;
  messages: Message[];
  metadata: Record<string, any>;
}

export class ContextCoordinator {
  private contexts: Map<string, UnifiedContext> = new Map();
  private logger: Logger;
  private maxContextAge: number = 24 * 60 * 60 * 1000; // 24 hours

  constructor(logger: Logger) {
    this.logger = logger;

    // Periodic cleanup
    setInterval(() => this.cleanupExpiredContexts(), 60 * 60 * 1000);
  }

  createContext(metadata?: Record<string, any>): UnifiedContext {
    const context: UnifiedContext = {
      sessionId: uuidv4(),
      createdAt: new Date(),
      lastUpdated: new Date(),
      messages: [],
      metadata: metadata || {}
    };

    this.contexts.set(context.sessionId, context);
    this.logger.debug('Context created', { sessionId: context.sessionId });

    return context;
  }

  getContext(sessionId: string): UnifiedContext {
    const context = this.contexts.get(sessionId);

    if (!context) {
      throw new Error(`Context not found: ${sessionId}`);
    }

    return context;
  }

  updateContext(sessionId: string, update: Partial<UnifiedContext>): void {
    const context = this.getContext(sessionId);

    Object.assign(context, update);
    context.lastUpdated = new Date();

    this.contexts.set(sessionId, context);
  }

  addMessage(sessionId: string, message: Omit<Message, 'timestamp'>): void {
    const context = this.getContext(sessionId);

    context.messages.push({
      ...message,
      timestamp: new Date()
    });

    context.lastUpdated = new Date();
  }

  mergeContexts(sourceId: string, targetId: string): void {
    const source = this.getContext(sourceId);
    const target = this.getContext(targetId);

    // Merge messages chronologically
    target.messages = [
      ...target.messages,
      ...source.messages
    ].sort((a, b) => a.timestamp.getTime() - b.timestamp.getTime());

    // Merge metadata
    target.metadata = {
      ...target.metadata,
      ...source.metadata
    };

    target.lastUpdated = new Date();

    this.contexts.delete(sourceId);
    this.logger.info('Contexts merged', { sourceId, targetId });
  }

  deleteContext(sessionId: string): void {
    this.contexts.delete(sessionId);
    this.logger.debug('Context deleted', { sessionId });
  }

  private cleanupExpiredContexts(): void {
    const now = Date.now();
    let cleaned = 0;

    for (const [sessionId, context] of this.contexts.entries()) {
      if (now - context.lastUpdated.getTime() > this.maxContextAge) {
        this.contexts.delete(sessionId);
        cleaned++;
      }
    }

    if (cleaned > 0) {
      this.logger.info('Cleaned up expired contexts', { count: cleaned });
    }
  }

  async saveAllContexts(): Promise<void> {
    // Implement persistence logic here
    this.logger.info('Saving all contexts', { count: this.contexts.size });
  }

  getStats(): { total: number; oldest: Date | null; newest: Date | null } {
    const contexts = Array.from(this.contexts.values());

    return {
      total: contexts.length,
      oldest: contexts.length > 0
        ? contexts.reduce((min, ctx) => ctx.createdAt < min ? ctx.createdAt : min, contexts[0].createdAt)
        : null,
      newest: contexts.length > 0
        ? contexts.reduce((max, ctx) => ctx.createdAt > max ? ctx.createdAt : max, contexts[0].createdAt)
        : null
    };
  }
}
```

### 7. Logger Utility

**`src/utils/logger.ts`**

```typescript
import winston from 'winston';
import { join } from 'path';

export type Logger = winston.Logger;

export function setupLogger(config: any): Logger {
  const transports: winston.transport[] = [];

  // Console transport
  if (config.outputs.includes('console')) {
    transports.push(
      new winston.transports.Console({
        format: winston.format.combine(
          winston.format.colorize(),
          winston.format.timestamp(),
          winston.format.printf(({ timestamp, level, message, ...meta }) => {
            let metaStr = '';
            if (Object.keys(meta).length > 0) {
              metaStr = '\n' + JSON.stringify(meta, null, 2);
            }
            return `${timestamp} [${level}]: ${message}${metaStr}`;
          })
        )
      })
    );
  }

  // File transport
  if (config.outputs.includes('file')) {
    transports.push(
      new winston.transports.File({
        filename: config.filePath,
        format: winston.format.combine(
          winston.format.timestamp(),
          winston.format.json()
        ),
        maxsize: parseSize(config.rotation.maxSize),
        maxFiles: config.rotation.maxFiles
      })
    );
  }

  return winston.createLogger({
    level: config.level,
    transports
  });
}

function parseSize(size: string): number {
  const units: Record<string, number> = {
    'k': 1024,
    'm': 1024 * 1024,
    'g': 1024 * 1024 * 1024
  };

  const match = size.match(/^(\d+)([kmg])$/i);
  if (!match) return 10 * 1024 * 1024; // Default 10MB

  return parseInt(match[1]) * units[match[2].toLowerCase()];
}
```

### 8. Package Configuration

**`package.json`**

```json
{
  "name": "multi-ai-mcp-server",
  "version": "1.0.0",
  "description": "Unified MCP server for multiple AI providers",
  "type": "module",
  "main": "dist/index.js",
  "bin": {
    "multi-ai-mcp": "./dist/index.js"
  },
  "scripts": {
    "dev": "tsx watch src/index.ts",
    "build": "tsup",
    "start": "node dist/index.js",
    "test": "vitest",
    "test:coverage": "vitest --coverage",
    "lint": "eslint src --ext .ts",
    "format": "prettier --write \"src/**/*.ts\"",
    "typecheck": "tsc --noEmit"
  },
  "keywords": [
    "mcp",
    "ai",
    "claude",
    "openai",
    "gemini",
    "model-context-protocol"
  ],
  "author": "",
  "license": "MIT",
  "dependencies": {
    "@anthropic-ai/sdk": "^0.32.0",
    "@modelcontextprotocol/sdk": "^1.0.4",
    "dotenv": "^16.4.5",
    "express": "^4.21.2",
    "openai": "^4.73.0",
    "@google/generative-ai": "^0.21.0",
    "elevenlabs-node": "^1.2.2",
    "axios": "^1.7.9",
    "winston": "^3.17.0",
    "zod": "^3.25.1",
    "uuid": "^11.0.3"
  },
  "devDependencies": {
    "@types/express": "^5.0.0",
    "@types/node": "^22.10.2",
    "@types/uuid": "^10.0.0",
    "@typescript-eslint/eslint-plugin": "^8.18.2",
    "@typescript-eslint/parser": "^8.18.2",
    "eslint": "^9.17.0",
    "prettier": "^3.4.2",
    "tsup": "^8.3.5",
    "tsx": "^4.19.2",
    "typescript": "^5.7.2",
    "vitest": "^2.1.8"
  },
  "engines": {
    "node": ">=20.0.0"
  }
}
```

### 9. TypeScript Configuration

**`tsconfig.json`**

```json
{
  "compilerOptions": {
    "target": "ES2022",
    "module": "ESNext",
    "moduleResolution": "bundler",
    "lib": ["ES2022"],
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
    "noUnusedLocals": true,
    "noUnusedParameters": true,
    "noImplicitReturns": true,
    "noFallthroughCasesInSwitch": true,
    "allowSyntheticDefaultImports": true
  },
  "include": ["src/**/*"],
  "exclude": ["node_modules", "dist", "tests"]
}
```

### 10. Build Configuration

**`tsup.config.ts`**

```typescript
import { defineConfig } from 'tsup';

export default defineConfig({
  entry: ['src/index.ts'],
  format: ['esm'],
  target: 'node20',
  outDir: 'dist',
  clean: true,
  sourcemap: true,
  dts: true,
  splitting: false,
  bundle: true,
  minify: false,
  shims: true,
  skipNodeModulesBundle: true,
  external: [
    '@anthropic-ai/sdk',
    '@modelcontextprotocol/sdk',
    'openai',
    '@google/generative-ai',
    'elevenlabs-node'
  ]
});
```

---

## Security & Error Handling

### Error Handling Strategy

```typescript
// src/utils/errors.ts

export class MCPError extends Error {
  constructor(
    message: string,
    public code: string,
    public statusCode: number = 500,
    public details?: any
  ) {
    super(message);
    this.name = 'MCPError';
  }
}

export class ProviderError extends MCPError {
  constructor(
    message: string,
    public provider: string,
    details?: any
  ) {
    super(message, 'PROVIDER_ERROR', 502, details);
    this.name = 'ProviderError';
  }
}

export class ContextError extends MCPError {
  constructor(message: string, details?: any) {
    super(message, 'CONTEXT_ERROR', 400, details);
    this.name = 'ContextError';
  }
}

export class AuthenticationError extends MCPError {
  constructor(message: string = 'Authentication failed') {
    super(message, 'AUTH_ERROR', 401);
    this.name = 'AuthenticationError';
  }
}

export class RateLimitError extends MCPError {
  constructor(message: string = 'Rate limit exceeded') {
    super(message, 'RATE_LIMIT', 429);
    this.name = 'RateLimitError';
  }
}

// Error handler middleware
export function errorHandler(error: Error, logger: Logger): MCPError {
  if (error instanceof MCPError) {
    logger.error('MCP Error', {
      code: error.code,
      message: error.message,
      details: error.details
    });
    return error;
  }

  // Unknown error
  logger.error('Unknown error', { error });
  return new MCPError(
    'Internal server error',
    'INTERNAL_ERROR',
    500,
    { originalError: error.message }
  );
}
```

### Security Best Practices

1. **API Key Management**
   - Store all API keys in environment variables
   - Never commit `.env` files
   - Use secret management services in production (AWS Secrets Manager, HashiCorp Vault)

2. **Rate Limiting**
   ```typescript
   // src/middleware/ratelimit.ts
   import rateLimit from 'express-rate-limit';

   export const rateLimiter = rateLimit({
     windowMs: 60 * 1000, // 1 minute
     max: 100, // Max requests per window
     message: 'Too many requests from this IP',
     standardHeaders: true,
     legacyHeaders: false
   });
   ```

3. **Input Validation**
   - Always validate inputs with Zod schemas
   - Sanitize user inputs to prevent injection attacks
   - Validate file uploads and limit sizes

4. **Authentication**
   ```typescript
   // src/middleware/auth.ts
   export function authenticateRequest(req: Request, res: Response, next: NextFunction) {
     const token = req.headers.authorization?.split(' ')[1];

     if (!token) {
       return res.status(401).json({ error: 'No token provided' });
     }

     // Verify token (JWT, API key, etc.)
     // ...

     next();
   }
   ```

5. **Logging & Monitoring**
   - Log all requests and errors
   - Monitor API usage and costs
   - Set up alerts for unusual patterns
   - Redact sensitive information from logs

---

## Deployment Strategies

### Local Development

```bash
# Clone repository
git clone <repo-url>
cd multi-ai-mcp-server

# Install dependencies
npm install

# Setup environment
cp .env.example .env
# Edit .env with your API keys

# Run in development mode
npm run dev
```

### VSCode Integration

**`.vscode/settings.json`**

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

**`~/Library/Application Support/Claude/claude_desktop_config.json` (macOS)**

```json
{
  "mcpServers": {
    "multi-ai": {
      "command": "node",
      "args": ["/Users/username/multi-ai-mcp-server/dist/index.js"],
      "env": {
        "ANTHROPIC_API_KEY": "your-key",
        "OPENAI_API_KEY": "your-key"
      }
    }
  }
}
```

### Docker Deployment

**`Dockerfile`**

```dockerfile
FROM node:20-alpine

WORKDIR /app

# Copy package files
COPY package*.json ./

# Install dependencies
RUN npm ci --only=production

# Copy source
COPY . .

# Build
RUN npm run build

# Expose ports
EXPOSE 3000 9090

# Health check
HEALTHCHECK --interval=30s --timeout=3s \
  CMD node -e "require('http').get('http://localhost:3000/health', (r) => process.exit(r.statusCode === 200 ? 0 : 1))"

# Run
CMD ["npm", "start"]
```

**`docker-compose.yml`**

```yaml
version: '3.8'

services:
  mcp-server:
    build: .
    ports:
      - "3000:3000"
      - "9090:9090"
    environment:
      - NODE_ENV=production
      - LOG_LEVEL=info
    env_file:
      - .env
    volumes:
      - ./data:/app/data
      - ./logs:/app/logs
    restart: unless-stopped
    healthcheck:
      test: ["CMD", "curl", "-f", "http://localhost:3000/health"]
      interval: 30s
      timeout: 10s
      retries: 3
```

### Cloud Deployment (Cloudflare Workers)

```typescript
// worker.ts
import { MultiAIMCPServer } from './server';

export default {
  async fetch(request: Request, env: Env): Promise<Response> {
    const server = new MultiAIMCPServer({
      name: 'multi-ai-mcp-server',
      version: '1.0.0',
      logger: console
    });

    // Handle MCP requests over HTTP
    if (request.method === 'POST' && new URL(request.url).pathname === '/mcp') {
      const body = await request.json();
      const response = await server.handleRequest(body);
      return Response.json(response);
    }

    return new Response('MCP Server Running', { status: 200 });
  }
};
```

---

## Testing Strategy

### Unit Tests

**`tests/unit/providers/claude.test.ts`**

```typescript
import { describe, it, expect, beforeEach, vi } from 'vitest';
import { ClaudeProvider } from '../../../src/providers/claude';

describe('ClaudeProvider', () => {
  let provider: ClaudeProvider;

  beforeEach(() => {
    provider = new ClaudeProvider({
      id: 'claude',
      name: 'Claude',
      enabled: true,
      type: 'chat',
      priority: 1,
      config: {
        apiKeyEnv: 'ANTHROPIC_API_KEY',
        model: 'claude-sonnet-4-5-20250929',
        maxTokens: 4096
      },
      capabilities: ['chat', 'streaming']
    }, console as any);
  });

  it('should initialize successfully', async () => {
    await provider.initialize();
    expect(provider.isInitialized()).toBe(true);
  });

  it('should handle chat requests', async () => {
    await provider.initialize();

    const response = await provider.chat(
      { message: 'Hello' },
      { sessionId: '123', messages: [], metadata: {} }
    );

    expect(response.content).toBeTruthy();
    expect(response.metadata?.model).toBeTruthy();
  });
});
```

### Integration Tests

**`tests/integration/multi-provider.test.ts`**

```typescript
import { describe, it, expect, beforeAll } from 'vitest';
import { MultiAIMCPServer } from '../../src/server';

describe('Multi-Provider Integration', () => {
  let server: MultiAIMCPServer;

  beforeAll(async () => {
    server = new MultiAIMCPServer({
      name: 'test-server',
      version: '1.0.0',
      logger: console as any
    });

    await server.initializeProviders([
      // Provider configs...
    ]);
  });

  it('should route to correct provider', async () => {
    const response = await server.chat({
      provider: 'claude',
      message: 'test'
    });

    expect(response.provider).toBe('claude');
  });
});
```

---

## References

### Official Documentation

- [Model Context Protocol Introduction](https://www.anthropic.com/news/model-context-protocol)
- [MCP TypeScript SDK](https://github.com/modelcontextprotocol/typescript-sdk)
- [Building MCP Clients - Node.js](https://modelcontextprotocol.info/docs/tutorials/building-a-client-node/)
- [MCP Server Implementation Guide](https://github.com/anthropics/skills/blob/main/mcp-builder/reference/node_mcp_server.md)

### Architecture & Patterns

- [MCP: From Chaos to Harmony — Building AI Integrations](https://medium.com/@richardhightower/mcp-from-chaos-to-harmony-building-ai-integrations-with-the-model-context-protocol-98123d374ac4)
- [Agentic MCP and A2A Architecture Guide](https://medium.com/@anil.jain.baba/agentic-mcp-and-a2a-architecture-a-comprehensive-guide-0ddf4359e152)
- [Transform MCP Architecture with AgentCore Gateway](https://aws.amazon.com/blogs/machine-learning/transform-your-mcp-architecture-unite-mcp-servers-through-agentcore-gateway/)

### Implementation Examples

- [MCP Servers Repository](https://github.com/modelcontextprotocol/servers)
- [How to Build an MCP Server in Node.js](https://snyk.io/articles/how-to-build-an-mcp-server-in-node-js-to-provide-up-to-date-api/)
- [Build MCP Server in C#](https://devblogs.microsoft.com/dotnet/build-a-model-context-protocol-mcp-server-in-csharp/)

### Protocol & Specifications

- [MCP Roadmap](https://modelcontextprotocol.io/development/roadmap)
- [MCP Spec Updates](https://auth0.com/blog/mcp-specs-update-all-about-auth/)
- [Model Context Protocol - Wikipedia](https://en.wikipedia.org/wiki/Model_Context_Protocol)

---

## Next Steps

1. **Initialize Project**
   ```bash
   npm init
   npm install @modelcontextprotocol/sdk zod winston
   ```

2. **Create Provider Plugins**
   - Implement each AI provider following the BaseAIProvider interface
   - Add provider-specific configurations

3. **Configure Transport**
   - Choose stdio for CLI usage
   - Add HTTP/SSE for remote access

4. **Test Integration**
   - Test with VSCode MCP client
   - Test with Claude Desktop
   - Verify context sharing across providers

5. **Deploy**
   - Choose deployment strategy (local, Docker, cloud)
   - Set up monitoring and logging
   - Configure CI/CD pipeline

---

**Document Version:** 1.0.0
**Last Updated:** November 2025
**Maintained By:** Claude Code Architecture Team
