# Multi-AI MCP Server - Architecture Visualization

## System Architecture Layers

```
┌────────────────────────────────────────────────────────────────────────┐
│                        CLIENT/HOST LAYER                               │
│                                                                        │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐  ┌──────────┐ │
│  │              │  │              │  │              │  │          │ │
│  │   VSCode     │  │   Claude     │  │   Custom     │  │   CLI    │ │
│  │     IDE      │  │   Desktop    │  │     Apps     │  │   Tools  │ │
│  │              │  │              │  │              │  │          │ │
│  └──────┬───────┘  └──────┬───────┘  └──────┬───────┘  └────┬─────┘ │
│         │                 │                 │               │        │
│         └─────────────────┴─────────────────┴───────────────┘        │
└────────────────────────────────┬───────────────────────────────────────┘
                                 │
                        MCP Protocol (JSON-RPC 2.0)
                        Transport: stdio / HTTP / SSE
                                 │
┌────────────────────────────────┼───────────────────────────────────────┐
│                    MCP SERVER CORE LAYER                               │
│                                │                                       │
│  ┌────────────────────────────▼─────────────────────────────────┐    │
│  │                    MCP Server Gateway                         │    │
│  │  ┌────────────────────────────────────────────────────────┐  │    │
│  │  │                                                         │  │    │
│  │  │  ┌─────────────┐  ┌──────────────┐  ┌──────────────┐  │  │    │
│  │  │  │  Protocol   │  │  Transport   │  │   Session    │  │  │    │
│  │  │  │   Handler   │  │   Manager    │  │   Manager    │  │  │    │
│  │  │  │  (JSON-RPC) │  │ stdio/HTTP   │  │              │  │  │    │
│  │  │  └─────────────┘  └──────────────┘  └──────────────┘  │  │    │
│  │  │                                                         │  │    │
│  │  │  ┌─────────────┐  ┌──────────────┐  ┌──────────────┐  │  │    │
│  │  │  │   Context   │  │    Error     │  │   Logger &   │  │  │    │
│  │  │  │ Coordinator │  │   Handler    │  │   Metrics    │  │  │    │
│  │  │  │             │  │              │  │              │  │  │    │
│  │  │  └─────────────┘  └──────────────┘  └──────────────┘  │  │    │
│  │  └────────────────────────────────────────────────────────┘  │    │
│  └────────────────────────────┬──────────────────────────────────┘    │
│                               │                                        │
│  ┌────────────────────────────▼──────────────────────────────────┐    │
│  │              Provider Abstraction Layer                        │    │
│  │  ┌───────────────┐  ┌────────────────┐  ┌─────────────────┐  │    │
│  │  │   Provider    │  │    Context     │  │    Resource     │  │    │
│  │  │    Router     │  │     Merger     │  │     Manager     │  │    │
│  │  │   & Registry  │  │   & Sharing    │  │                 │  │    │
│  │  └───────────────┘  └────────────────┘  └─────────────────┘  │    │
│  └───────────────────────────┬──────────────────────────────────┘    │
└────────────────────────────────┼───────────────────────────────────────┘
                                 │
┌────────────────────────────────┼───────────────────────────────────────┐
│                 AI PROVIDER PLUGINS LAYER                              │
│                                │                                       │
│  ┌────────────┬───────────┬────┼────────┬───────────┬────────────┐   │
│  │            │           │         │           │            │   │
│  ▼            ▼           ▼         ▼           ▼            ▼   │
│                                                                   │
│ ┌──────────┐ ┌──────────┐ ┌──────────┐ ┌──────────┐ ┌──────────┐ │
│ │          │ │          │ │          │ │          │ │          │ │
│ │  Claude  │ │  OpenAI  │ │  Gemini  │ │  Eleven  │ │   Suno   │ │
│ │  Plugin  │ │   GPT    │ │  Plugin  │ │   Labs   │ │  Plugin  │ │
│ │          │ │  Plugin  │ │          │ │  Plugin  │ │          │ │
│ │          │ │          │ │          │ │          │ │          │ │
│ │ Features │ │ Features │ │ Features │ │ Features │ │ Features │ │
│ │  • Chat  │ │  • Chat  │ │  • Chat  │ │  • TTS   │ │  • Music │ │
│ │  • Code  │ │  • Code  │ │  • Vision│ │  • Voice │ │  • Audio │ │
│ │  • Vision│ │  • Vision│ │  • Multi │ │  • Clone │ │   Gen    │ │
│ │  • Tools │ │  • Embed │ │   modal  │ │          │ │          │ │
│ │          │ │          │ │          │ │          │ │          │ │
│ └────┬─────┘ └────┬─────┘ └────┬─────┘ └────┬─────┘ └────┬─────┘ │
│      │            │            │            │            │        │
└──────┼────────────┼────────────┼────────────┼────────────┼─────────┘
       │            │            │            │            │
       │            │            │            │            │
┌──────┼────────────┼────────────┼────────────┼────────────┼─────────┐
│      │            │            │            │            │         │
│      ▼            ▼            ▼            ▼            ▼         │
│                                                                    │
│              EXTERNAL AI SERVICE APIS                              │
│                                                                    │
│  ┌───────────┐ ┌───────────┐ ┌───────────┐ ┌───────────┐ ┌─────┐ │
│  │           │ │           │ │           │ │           │ │     │ │
│  │ Anthropic │ │  OpenAI   │ │ Google AI │ │ ElevenLabs│ │Suno │ │
│  │    API    │ │    API    │ │    API    │ │    API    │ │ API │ │
│  │           │ │           │ │           │ │           │ │     │ │
│  └───────────┘ └───────────┘ └───────────┘ └───────────┘ └─────┘ │
│                                                                    │
└────────────────────────────────────────────────────────────────────┘
```

## Data Flow Diagram

```
┌─────────┐
│ Client  │ 1. Send request (chat, tool call, resource request)
│  Host   │
└────┬────┘
     │
     ▼
┌────────────────────────────────────────────────────┐
│ Transport Layer                                    │
│  • stdio: stdin/stdout pipes                       │
│  • HTTP: REST endpoints                            │
│  • SSE: Server-Sent Events for streaming           │
└────┬───────────────────────────────────────────────┘
     │
     ▼
┌────────────────────────────────────────────────────┐
│ Protocol Handler (JSON-RPC 2.0)                    │
│  • Parse incoming request                          │
│  • Validate against schema                         │
│  • Route to appropriate handler                    │
└────┬───────────────────────────────────────────────┘
     │
     ▼
┌────────────────────────────────────────────────────┐
│ Context Coordinator                                │
│  • Retrieve/Create session context                 │
│  • Merge conversation history                      │
│  • Track provider-specific state                   │
└────┬───────────────────────────────────────────────┘
     │
     ▼
┌────────────────────────────────────────────────────┐
│ Provider Router                                    │
│  • Select target provider (explicit or default)    │
│  • Check provider availability                     │
│  • Apply rate limiting                             │
└────┬───────────────────────────────────────────────┘
     │
     ▼
┌────────────────────────────────────────────────────┐
│ AI Provider Plugin                                 │
│  • Format request for provider API                 │
│  • Execute API call                                │
│  • Handle streaming if enabled                     │
│  • Parse and normalize response                    │
└────┬───────────────────────────────────────────────┘
     │
     ▼
┌────────────────────────────────────────────────────┐
│ Context Update                                     │
│  • Add request/response to context                 │
│  • Update metadata (tokens, latency)               │
│  • Persist if configured                           │
└────┬───────────────────────────────────────────────┘
     │
     ▼
┌────────────────────────────────────────────────────┐
│ Response Pipeline                                  │
│  • Format response for MCP protocol                │
│  • Add metadata                                    │
│  • Log metrics                                     │
└────┬───────────────────────────────────────────────┘
     │
     ▼
┌─────────┐
│ Client  │ Response delivered
│  Host   │
└─────────┘
```

## Component Interaction Sequence

```
User Request Flow:
==================

┌──────┐     ┌─────────┐     ┌──────────┐     ┌─────────┐     ┌──────────┐     ┌─────────┐
│Client│     │Transport│     │ Protocol │     │ Context │     │ Provider │     │External │
│      │     │ Manager │     │ Handler  │     │  Coord  │     │  Plugin  │     │   API   │
└───┬──┘     └────┬────┘     └────┬─────┘     └────┬────┘     └────┬─────┘     └────┬────┘
    │             │               │                │               │                │
    │ 1. Request  │               │                │               │                │
    ├────────────>│               │                │               │                │
    │             │               │                │               │                │
    │             │ 2. Parse      │                │               │                │
    │             ├──────────────>│                │               │                │
    │             │               │                │               │                │
    │             │               │ 3. Get Context │               │                │
    │             │               ├───────────────>│               │                │
    │             │               │<───────────────┤               │                │
    │             │               │   Context      │               │                │
    │             │               │                │               │                │
    │             │               │ 4. Route Request               │                │
    │             │               ├───────────────────────────────>│                │
    │             │               │                                │                │
    │             │               │                                │ 5. API Call    │
    │             │               │                                ├───────────────>│
    │             │               │                                │<───────────────┤
    │             │               │                                │   Response     │
    │             │               │                                │                │
    │             │               │ 6. Update Context              │                │
    │             │               │<───────────────────────────────┤                │
    │             │               ├────────────────>│              │                │
    │             │               │                 │              │                │
    │             │ 7. Format     │                 │              │                │
    │             │<──────────────┤                 │              │                │
    │             │                                 │              │                │
    │ 8. Response │                                 │              │                │
    │<────────────┤                                 │              │                │
    │             │                                 │              │                │
```

## Provider Plugin Architecture

```
┌─────────────────────────────────────────────────┐
│           BaseAIProvider (Abstract)             │
├─────────────────────────────────────────────────┤
│ + initialize(): Promise<void>                   │
│ + shutdown(): Promise<void>                     │
│ + chat(request, context): Promise<Response>     │
│ + healthCheck(): Promise<HealthStatus>          │
│ # Optional methods:                             │
│   - stream()                                    │
│   - embeddings()                                │
│   - audio()                                     │
└─────────────────────────────────────────────────┘
                      ▲
                      │ extends
      ┌───────────────┼───────────────┐
      │               │               │
┌─────┴─────┐   ┌─────┴─────┐   ┌─────┴─────┐
│  Claude   │   │  OpenAI   │   │  Gemini   │
│  Provider │   │  Provider │   │  Provider │
├───────────┤   ├───────────┤   ├───────────┤
│- client   │   │- client   │   │- client   │
│+ chat()   │   │+ chat()   │   │+ chat()   │
│+ stream() │   │+ stream() │   │+ stream() │
│           │   │+ embed()  │   │           │
└───────────┘   └───────────┘   └───────────┘
```

## Context Management System

```
┌──────────────────────────────────────────────────────┐
│            UnifiedContext                            │
├──────────────────────────────────────────────────────┤
│ sessionId: string                                    │
│ createdAt: Date                                      │
│ lastUpdated: Date                                    │
│                                                      │
│ messages: [                                          │
│   {                                                  │
│     role: 'user' | 'assistant' | 'system'            │
│     content: string                                  │
│     timestamp: Date                                  │
│     provider?: string                                │
│   }                                                  │
│ ]                                                    │
│                                                      │
│ providerContexts: Map<providerId, context>           │
│ resources: Resource[]                                │
│ metadata: { ... }                                    │
└──────────────────────────────────────────────────────┘
                      │
                      │ managed by
                      ▼
┌──────────────────────────────────────────────────────┐
│          ContextCoordinator                          │
├──────────────────────────────────────────────────────┤
│ + createContext(): UnifiedContext                    │
│ + getContext(id): UnifiedContext                     │
│ + updateContext(id, update): void                    │
│ + mergeContexts(source, target): void                │
│ + addMessage(id, message): void                      │
│ - cleanupExpiredContexts(): void                     │
└──────────────────────────────────────────────────────┘
```

## Deployment Topologies

### Topology 1: Local Development (stdio)

```
┌────────────────────┐
│   VSCode / IDE     │
│                    │
│  ┌──────────────┐  │
│  │ MCP Client   │  │
│  └──────┬───────┘  │
│         │ stdio    │
└─────────┼──────────┘
          │
    ┌─────▼──────┐
    │ MCP Server │
    │   (stdio)  │
    └────────────┘
```

### Topology 2: Remote Server (HTTP/SSE)

```
┌─────────────┐       ┌─────────────┐       ┌─────────────┐
│   VSCode    │       │   Claude    │       │  Custom     │
│   Client    │       │   Desktop   │       │   Client    │
└──────┬──────┘       └──────┬──────┘       └──────┬──────┘
       │                     │                     │
       │        HTTPS/SSE    │                     │
       └──────────┬──────────┴─────────────────────┘
                  │
            ┌─────▼──────┐
            │Load Balancer│
            └─────┬──────┘
                  │
       ┌──────────┼──────────┐
       │          │          │
  ┌────▼───┐ ┌────▼───┐ ┌────▼───┐
  │ MCP    │ │ MCP    │ │ MCP    │
  │Server 1│ │Server 2│ │Server 3│
  └────────┘ └────────┘ └────────┘
```

### Topology 3: Containerized (Docker)

```
┌───────────────────────────────────────────┐
│         Docker Network                    │
│                                           │
│  ┌────────────────┐   ┌───────────────┐  │
│  │  MCP Server    │   │     Redis     │  │
│  │  Container     │──>│  (Session)    │  │
│  └────────┬───────┘   └───────────────┘  │
│           │                               │
│           │           ┌───────────────┐  │
│           └──────────>│  Prometheus   │  │
│                       │  (Metrics)    │  │
│                       └───────┬───────┘  │
│                               │           │
│                       ┌───────▼───────┐  │
│                       │   Grafana     │  │
│                       │ (Monitoring)  │  │
│                       └───────────────┘  │
└───────────────────────────────────────────┘
```

## Security Layers

```
┌────────────────────────────────────────────┐
│  External Request                          │
└───────────────┬────────────────────────────┘
                │
                ▼
┌────────────────────────────────────────────┐
│  Layer 1: Authentication                   │
│  • API Key / Bearer Token                  │
│  • OAuth 2.0 (future)                      │
└───────────────┬────────────────────────────┘
                │
                ▼
┌────────────────────────────────────────────┐
│  Layer 2: Rate Limiting                    │
│  • Global limits                           │
│  • Per-provider limits                     │
│  • Token-based throttling                  │
└───────────────┬────────────────────────────┘
                │
                ▼
┌────────────────────────────────────────────┐
│  Layer 3: Input Validation                 │
│  • Zod schema validation                   │
│  • Sanitization                            │
│  • Size limits                             │
└───────────────┬────────────────────────────┘
                │
                ▼
┌────────────────────────────────────────────┐
│  Layer 4: API Key Management               │
│  • Environment variables                   │
│  • Secrets manager (production)            │
│  • Key rotation support                    │
└───────────────┬────────────────────────────┘
                │
                ▼
┌────────────────────────────────────────────┐
│  Layer 5: Audit Logging                    │
│  • Request/response logging                │
│  • Metric collection                       │
│  • Error tracking                          │
└────────────────────────────────────────────┘
```

## Technology Stack Overview

```
┌─────────────────────────────────────────────────────┐
│                 Application Layer                   │
│  • TypeScript 5.7+                                  │
│  • Node.js 20+ Runtime                              │
│  • ES Modules                                       │
└─────────────────────────────────────────────────────┘
                      │
┌─────────────────────┼───────────────────────────────┐
│           Core Dependencies                         │
│  • @modelcontextprotocol/sdk  MCP Protocol          │
│  • Zod                         Schema Validation    │
│  • Winston                     Logging              │
│  • Express                     HTTP Server          │
└─────────────────────┬───────────────────────────────┘
                      │
┌─────────────────────┼───────────────────────────────┐
│           AI Provider SDKs                          │
│  • @anthropic-ai/sdk          Claude                │
│  • openai                     GPT/OpenAI            │
│  • @google/generative-ai      Gemini                │
│  • elevenlabs-node            ElevenLabs            │
│  • Custom Integrations        Others                │
└─────────────────────┬───────────────────────────────┘
                      │
┌─────────────────────┼───────────────────────────────┐
│        Infrastructure & Tools                       │
│  • tsup                       Build Tool            │
│  • Vitest                     Testing               │
│  • ESLint + Prettier          Code Quality          │
│  • Docker                     Containerization      │
└─────────────────────────────────────────────────────┘
```

This architecture provides a robust, scalable, and maintainable foundation for integrating multiple AI services through a unified MCP interface.
