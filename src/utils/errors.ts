import { Logger } from './logger.js';

export class MCPError extends Error {
  constructor(
    message: string,
    public code: string,
    public statusCode: number = 500,
    public details?: any
  ) {
    super(message);
    this.name = 'MCPError';
    Error.captureStackTrace(this, this.constructor);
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

export class ValidationError extends MCPError {
  constructor(message: string, details?: any) {
    super(message, 'VALIDATION_ERROR', 400, details);
    this.name = 'ValidationError';
  }
}

// Error handler utility
export function handleError(error: Error, logger: Logger): MCPError {
  if (error instanceof MCPError) {
    logger.error('MCP Error', {
      code: error.code,
      message: error.message,
      details: error.details,
      stack: error.stack
    });
    return error;
  }

  // Unknown error
  logger.error('Unknown error', {
    error: error.message,
    stack: error.stack
  });

  return new MCPError(
    'Internal server error',
    'INTERNAL_ERROR',
    500,
    { originalError: error.message }
  );
}
