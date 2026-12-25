import { randomBytes } from 'node:crypto';
import path from 'node:path';

export interface ServerConfig {
  port: number;
  host: string;
  dataDir: string;
  dbPath: string;
  blobDir: string;
  backupDir: string;
  jwtSecret: string;
  accessTokenTtlSec: number;
  refreshTokenTtlSec: number;
  maxBlobBytes: number;
  allowedOrigins: string[] | boolean;
}

export function loadConfig(overrides: Partial<ServerConfig> = {}): ServerConfig {
  const dataDir = overrides.dataDir ?? process.env.DATA_DIR ?? path.resolve(process.cwd(), 'data');
  const ephemeralSecret = randomBytes(32).toString('hex');
  return {
    port: Number(process.env.PORT ?? 8080),
    host: process.env.HOST ?? '0.0.0.0',
    dataDir,
    dbPath: path.join(dataDir, 'dailylifeos_server.sqlite'),
    blobDir: path.join(dataDir, 'vault_blobs'),
    backupDir: path.join(dataDir, 'backups'),
    jwtSecret: process.env.JWT_SECRET ?? ephemeralSecret,
    accessTokenTtlSec: 15 * 60,
    refreshTokenTtlSec: 30 * 24 * 60 * 60,
    maxBlobBytes: Number(process.env.MAX_BLOB_BYTES ?? 10 * 1024 * 1024),
    allowedOrigins: process.env.CORS_ORIGINS
      ? process.env.CORS_ORIGINS.split(',').map((s) => s.trim())
      : true,
    ...overrides,
  };
}
