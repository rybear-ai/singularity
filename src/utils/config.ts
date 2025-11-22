import { config as dotenvConfig } from 'dotenv';
import { readFileSync } from 'fs';
import { join } from 'path';

// Load environment variables
dotenvConfig();

export interface ServerConfig {
  server: {
    name: string;
    version: string;
    description: string;
  };
  transport: {
    mode: 'stdio' | 'http';
    http?: {
      enabled: boolean;
      port: number;
      host: string;
      cors?: {
        enabled: boolean;
        origins: string[];
      };
    };
  };
  context: {
    maxHistoryLength: number;
    persistToDisk: boolean;
    storagePath: string;
    ttl: number;
  };
  logging: {
    level: string;
    format: string;
    outputs: string[];
    filePath?: string;
    rotation?: {
      maxSize: string;
      maxFiles: number;
    };
  };
  security: {
    rateLimit: {
      enabled: boolean;
      maxRequests: number;
      windowMs: number;
    };
  };
}

export interface ProviderConfig {
  id: string;
  name: string;
  enabled: boolean;
  type: string;
  priority: number;
  config: Record<string, any>;
  capabilities: string[];
  rateLimit?: {
    requestsPerMinute?: number;
    tokensPerMinute?: number;
  };
}

export interface ProvidersConfig {
  providers: ProviderConfig[];
  routing: {
    defaultProvider: string;
    fallbackChain: string[];
    taskRouting: Record<string, string[]>;
  };
}

export async function loadConfig(): Promise<{
  server: ServerConfig;
  providers: ProvidersConfig;
}> {
  const env = process.env.NODE_ENV || 'development';

  // Load server configuration
  const defaultConfig = JSON.parse(
    readFileSync(join(process.cwd(), 'config', 'default.json'), 'utf-8')
  );

  let envConfig = {};
  try {
    envConfig = JSON.parse(
      readFileSync(join(process.cwd(), 'config', `${env}.json`), 'utf-8')
    );
  } catch {
    // Environment-specific config is optional
  }

  const serverConfig: ServerConfig = {
    ...defaultConfig,
    ...envConfig
  };

  // Load provider configuration
  const providersConfig: ProvidersConfig = JSON.parse(
    readFileSync(join(process.cwd(), 'config', 'providers.json'), 'utf-8')
  );

  return {
    server: serverConfig,
    providers: providersConfig
  };
}
