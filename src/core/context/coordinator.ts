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

    // Periodic cleanup of expired contexts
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
    // TODO: Implement persistence logic (file system, database, etc.)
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
