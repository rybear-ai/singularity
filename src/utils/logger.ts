import winston from 'winston';

export type Logger = winston.Logger;

export interface LoggerConfig {
  level: string;
  format: string;
  outputs: string[];
  filePath?: string;
  rotation?: {
    maxSize: string;
    maxFiles: number;
  };
}

export function setupLogger(config: LoggerConfig): Logger {
  const transports: winston.transport[] = [];

  // Console transport
  if (config.outputs.includes('console')) {
    transports.push(
      new winston.transports.Console({
        format: winston.format.combine(
          winston.format.colorize(),
          winston.format.timestamp({ format: 'YYYY-MM-DD HH:mm:ss' }),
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
  if (config.outputs.includes('file') && config.filePath) {
    transports.push(
      new winston.transports.File({
        filename: config.filePath,
        format: winston.format.combine(
          winston.format.timestamp(),
          winston.format.json()
        ),
        maxsize: config.rotation ? parseSize(config.rotation.maxSize) : undefined,
        maxFiles: config.rotation?.maxFiles
      })
    );
  }

  return winston.createLogger({
    level: config.level || 'info',
    transports,
    exitOnError: false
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
