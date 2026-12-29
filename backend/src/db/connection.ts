import fs from 'node:fs';
import path from 'node:path';
import { DatabaseSync } from 'node:sqlite';

const SCHEMA_SQL = `
PRAGMA foreign_keys = ON;

CREATE TABLE IF NOT EXISTS users (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  email TEXT NOT NULL UNIQUE COLLATE NOCASE,
  password_hash TEXT NOT NULL,
  password_salt TEXT NOT NULL,
  display_name TEXT NOT NULL DEFAULT 'User',
  recovery_hash TEXT,
  recovery_salt TEXT,
  failed_logins INTEGER NOT NULL DEFAULT 0,
  locked_until_ms INTEGER NOT NULL DEFAULT 0,
  created_at_ms INTEGER NOT NULL
);

CREATE TABLE IF NOT EXISTS server_settings (
  key TEXT PRIMARY KEY,
  value TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS devices (
  id TEXT PRIMARY KEY,
  user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  name TEXT NOT NULL DEFAULT 'Device',
  platform TEXT NOT NULL DEFAULT 'Unknown',
  created_at_ms INTEGER NOT NULL DEFAULT 0,
  last_seen_ms INTEGER NOT NULL
);

CREATE TABLE IF NOT EXISTS refresh_tokens (
  token_hash TEXT PRIMARY KEY,
  user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  device_id TEXT NOT NULL,
  expires_at_ms INTEGER NOT NULL,
  revoked INTEGER NOT NULL DEFAULT 0,
  created_at_ms INTEGER NOT NULL
);

CREATE TABLE IF NOT EXISTS sync_entities (
  user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  entity_type TEXT NOT NULL,
  entity_uuid TEXT NOT NULL,
  payload_json TEXT NOT NULL,
  hlc_timestamp TEXT NOT NULL,
  is_deleted INTEGER NOT NULL DEFAULT 0,
  server_seq INTEGER NOT NULL,
  updated_by_device TEXT NOT NULL,
  PRIMARY KEY (user_id, entity_type, entity_uuid)
);

CREATE TABLE IF NOT EXISTS sync_log (
  server_seq INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  entity_type TEXT NOT NULL,
  entity_uuid TEXT NOT NULL,
  payload_json TEXT NOT NULL,
  hlc_timestamp TEXT NOT NULL,
  is_deleted INTEGER NOT NULL DEFAULT 0,
  updated_by_device TEXT NOT NULL,
  committed_at_ms INTEGER NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_sync_log_user_seq
  ON sync_log(user_id, server_seq);

CREATE TABLE IF NOT EXISTS file_blobs (
  blob_uuid TEXT PRIMARY KEY,
  user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  mime_type TEXT NOT NULL DEFAULT 'application/octet-stream',
  byte_size INTEGER NOT NULL,
  sha256_hex TEXT NOT NULL,
  created_at_ms INTEGER NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_file_blobs_user
  ON file_blobs(user_id);
`;

export function openDatabase(dbPath: string): DatabaseSync {
  if (dbPath !== ':memory:') {
    fs.mkdirSync(path.dirname(dbPath), { recursive: true });
  }
  const db = new DatabaseSync(dbPath);
  if (dbPath !== ':memory:') {
    db.exec('PRAGMA journal_mode = WAL;');
  }
  db.exec('PRAGMA synchronous = NORMAL;');
  db.exec('PRAGMA busy_timeout = 5000;');
  db.exec('PRAGMA foreign_keys = ON;');
  db.exec('PRAGMA cache_size = -64000;');
  db.exec('PRAGMA temp_store = MEMORY;');
  db.exec(SCHEMA_SQL);
  applyIdempotentMigrations(db);
  return db;
}

function getColumnNames(db: DatabaseSync, table: string): Set<string> {
  const rows = db.prepare(`PRAGMA table_info(${table})`).all() as Array<{ name: string }>;
  return new Set(rows.map((r) => r.name));
}

function applyIdempotentMigrations(db: DatabaseSync): void {
  const userCols = getColumnNames(db, 'users');
  if (!userCols.has('recovery_hash')) {
    db.exec('ALTER TABLE users ADD COLUMN recovery_hash TEXT;');
  }
  if (!userCols.has('recovery_salt')) {
    db.exec('ALTER TABLE users ADD COLUMN recovery_salt TEXT;');
  }
  if (!userCols.has('failed_logins')) {
    db.exec('ALTER TABLE users ADD COLUMN failed_logins INTEGER NOT NULL DEFAULT 0;');
  }
  if (!userCols.has('locked_until_ms')) {
    db.exec('ALTER TABLE users ADD COLUMN locked_until_ms INTEGER NOT NULL DEFAULT 0;');
  }

  const deviceCols = getColumnNames(db, 'devices');
  if (!deviceCols.has('platform')) {
    db.exec("ALTER TABLE devices ADD COLUMN platform TEXT NOT NULL DEFAULT 'Unknown';");
  }
  if (!deviceCols.has('created_at_ms')) {
    db.exec('ALTER TABLE devices ADD COLUMN created_at_ms INTEGER NOT NULL DEFAULT 0;');
  }
}

export function getOrCreateSetting(
  db: DatabaseSync,
  key: string,
  factory: () => string,
): string {
  const existing = db.prepare('SELECT value FROM server_settings WHERE key = ?').get(key) as
    | { value: string }
    | undefined;
  if (existing && existing.value.length > 0) {
    return existing.value;
  }
  const value = factory();
  db.prepare(
    'INSERT INTO server_settings (key, value) VALUES (?, ?) ON CONFLICT(key) DO NOTHING',
  ).run(key, value);
  const stored = db.prepare('SELECT value FROM server_settings WHERE key = ?').get(key) as
    | { value: string }
    | undefined;
  return stored?.value ?? value;
}

export function createHotBackup(db: DatabaseSync, backupDir: string): string {
  fs.mkdirSync(backupDir, { recursive: true });
  const stamp = new Date().toISOString().slice(0, 10);
  const dest = path.join(backupDir, `dailylifeos-${stamp}.sqlite`);
  const escaped = dest.replaceAll("'", "''");
  if (fs.existsSync(dest)) {
    fs.unlinkSync(dest);
  }
  db.exec(`VACUUM INTO '${escaped}';`);
  return dest;
}
