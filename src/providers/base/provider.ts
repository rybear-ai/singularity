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

  // Optional methods - providers can override if supported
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

  getConfig(): ProviderConfig {
    return this.config;
  }
}
