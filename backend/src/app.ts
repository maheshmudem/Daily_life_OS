import fs from 'node:fs';
import path from 'node:path';
import type { DatabaseSync } from 'node:sqlite';
import cors from '@fastify/cors';
import helmet from '@fastify/helmet';
import rateLimit from '@fastify/rate-limit';
import Fastify, { type FastifyInstance, type FastifyReply, type FastifyRequest } from 'fastify';
import { z } from 'zod';
import { loadConfig, type ServerConfig } from './config/env.js';
import {
  compareHlc,
  hashPassword,
  randomToken,
  sha256Hex,
  signJwt,
  verifyJwt,
  verifyPassword,
  type JwtClaims,
} from './crypto.js';
import { createHotBackup, openDatabase } from './db/connection.js';
import { buildPairingPayload } from './pairing.js';

const UUID_REGEX = /^[a-zA-Z0-9_-]{8,80}$/;

const registerSchema = z.object({
  email: z.string().email().max(180),
  password: z.string().min(8).max(256),
  displayName: z.string().min(1).max(80).optional(),
  deviceId: z.string().min(4).max(100),
  deviceName: z.string().min(1).max(80).optional(),
});

const loginSchema = z.object({
  email: z.string().email().max(180),
  password: z.string().min(1).max(256),
  deviceId: z.string().min(4).max(100),
  deviceName: z.string().min(1).max(80).optional(),
});

const refreshSchema = z.object({
  refreshToken: z.string().min(16).max(512),
  deviceId: z.string().min(4).max(100),
});

const mutationSchema = z.object({
  entityType: z.string().min(1).max(60),
  entityUuid: z.string().min(4).max(120),
  payloadJson: z.string().max(512_000),
  hlcTimestamp: z.string().min(3).max(120),
  isDeleted: z.boolean().default(false),
});

const pushSchema = z.object({
  deviceId: z.string().min(4).max(100),
  lastServerSeq: z.number().int().min(0).default(0),
  mutations: z.array(mutationSchema).max(500),
});

export interface BuiltApp {
  app: FastifyInstance;
  db: DatabaseSync;
  config: ServerConfig;
  pairingToken: string;
}

declare module 'fastify' {
  interface FastifyRequest {
    authClaims?: JwtClaims;
  }
}

export async function buildApp(overrides: Partial<ServerConfig> = {}): Promise<BuiltApp> {
  const config = loadConfig(overrides);
  const db = openDatabase(config.dbPath);
  const pairingToken = randomToken(18);
  const startedAt = Date.now();

  if (config.dbPath !== ':memory:') {
    fs.mkdirSync(config.blobDir, { recursive: true });
  }

  const app = Fastify({
    logger: false,
    bodyLimit: Math.max(config.maxBlobBytes + 1024, 12 * 1024 * 1024),
  });

  await app.register(cors, { origin: config.allowedOrigins });
  await app.register(helmet, { contentSecurityPolicy: false });
  await app.register(rateLimit, { max: 300, timeWindow: '1 minute' });

  // Support raw encrypted octet-stream uploads for /v1/files/:blobUuid
  app.addContentTypeParser(
    'application/octet-stream',
    { parseAs: 'buffer' },
    (_req, body, done) => done(null, body),
  );

  // Prepared statements
  const stmtLatestSeq = db.prepare(
    'SELECT COALESCE(MAX(server_seq), 0) AS latest FROM sync_log WHERE user_id = ?',
  );
  const stmtGlobalLatestSeq = db.prepare(
    'SELECT COALESCE(MAX(server_seq), 0) AS latest FROM sync_log',
  );
  const stmtFindUser = db.prepare(
    'SELECT id, email, password_hash, password_salt, display_name FROM users WHERE email = ?',
  );
  const stmtInsertUser = db.prepare(
    'INSERT INTO users (email, password_hash, password_salt, display_name, created_at_ms) VALUES (?, ?, ?, ?, ?)',
  );
  const stmtUpsertDevice = db.prepare(
    `INSERT INTO devices (id, user_id, name, last_seen_ms) VALUES (?, ?, ?, ?)
     ON CONFLICT(id) DO UPDATE SET name = excluded.name, last_seen_ms = excluded.last_seen_ms`,
  );
  const stmtInsertRefresh = db.prepare(
    'INSERT INTO refresh_tokens (token_hash, user_id, device_id, expires_at_ms, revoked, created_at_ms) VALUES (?, ?, ?, ?, 0, ?)',
  );
  const stmtFindRefresh = db.prepare(
    'SELECT token_hash, user_id, device_id, expires_at_ms, revoked FROM refresh_tokens WHERE token_hash = ?',
  );
  const stmtRevokeRefresh = db.prepare(
    'UPDATE refresh_tokens SET revoked = 1 WHERE token_hash = ?',
  );
  const stmtRevokeDeviceTokens = db.prepare(
    'UPDATE refresh_tokens SET revoked = 1 WHERE user_id = ? AND device_id = ?',
  );
  const stmtGetEntity = db.prepare(
    'SELECT payload_json, hlc_timestamp, is_deleted, server_seq, updated_by_device FROM sync_entities WHERE user_id = ? AND entity_type = ? AND entity_uuid = ?',
  );
  const stmtInsertLog = db.prepare(
    `INSERT INTO sync_log (user_id, entity_type, entity_uuid, payload_json, hlc_timestamp, is_deleted, updated_by_device, committed_at_ms)
     VALUES (?, ?, ?, ?, ?, ?, ?, ?)`,
  );
  const stmtUpsertEntity = db.prepare(
    `INSERT INTO sync_entities (user_id, entity_type, entity_uuid, payload_json, hlc_timestamp, is_deleted, server_seq, updated_by_device)
     VALUES (?, ?, ?, ?, ?, ?, ?, ?)
     ON CONFLICT(user_id, entity_type, entity_uuid) DO UPDATE SET
       payload_json = excluded.payload_json,
       hlc_timestamp = excluded.hlc_timestamp,
       is_deleted = excluded.is_deleted,
       server_seq = excluded.server_seq,
       updated_by_device = excluded.updated_by_device`,
  );
  const stmtPullLog = db.prepare(
    `SELECT server_seq, entity_type, entity_uuid, payload_json, hlc_timestamp, is_deleted, updated_by_device
     FROM sync_log
     WHERE user_id = ? AND server_seq > ?
     ORDER BY server_seq ASC
     LIMIT ?`,
  );

  function issueTokens(userId: number, email: string, deviceId: string) {
    const accessToken = signJwt({ sub: userId, email, deviceId }, config.jwtSecret, config.accessTokenTtlSec);
    const refreshToken = randomToken(32);
    const nowMs = Date.now();
    stmtInsertRefresh.run(
      sha256Hex(refreshToken),
      userId,
      deviceId,
      nowMs + config.refreshTokenTtlSec * 1000,
      nowMs,
    );
    return { accessToken, refreshToken, expiresInSec: config.accessTokenTtlSec };
  }

  async function requireAuth(req: FastifyRequest, reply: FastifyReply) {
    const header = req.headers.authorization;
    if (!header?.startsWith('Bearer ')) {
      return reply.code(401).send({ error: 'Missing bearer token' });
    }
    const claims = verifyJwt(header.slice(7).trim(), config.jwtSecret);
    if (!claims) {
      return reply.code(401).send({ error: 'Invalid or expired access token' });
    }
    req.authClaims = claims;
  }

  // ── Health ────────────────────────────────────────────────────────────────
  app.get('/v1/health', async () => {
    const walRow = db.prepare('PRAGMA journal_mode').get() as { journal_mode?: string } | undefined;
    const seqRow = stmtGlobalLatestSeq.get() as { latest: number };
    return {
      status: 'ok',
      version: '1.0.0',
      uptimeSec: Math.round((Date.now() - startedAt) / 1000),
      walMode: walRow?.journal_mode ?? 'memory',
      latestSeq: seqRow.latest,
      pairing: buildPairingPayload(config.port, pairingToken),
    };
  });

  // ── Auth ──────────────────────────────────────────────────────────────────
  app.post('/v1/auth/register', async (req, reply) => {
    const parsed = registerSchema.safeParse(req.body);
    if (!parsed.success) {
      return reply.code(400).send({ error: 'Invalid registration payload', details: parsed.error.flatten() });
    }
    const { email, password, displayName, deviceId, deviceName } = parsed.data;
    const existing = stmtFindUser.get(email);
    if (existing) {
      return reply.code(409).send({ error: 'An account with this email already exists' });
    }
    const { hash, salt } = hashPassword(password);
    const nowMs = Date.now();
    const info = stmtInsertUser.run(email, hash, salt, displayName ?? 'User', nowMs);
    const userId = Number(info.lastInsertRowid);
    stmtUpsertDevice.run(deviceId, userId, deviceName ?? 'Device', nowMs);
    const tokens = issueTokens(userId, email, deviceId);
    return reply.code(201).send({
      user: { id: userId, email, displayName: displayName ?? 'User' },
      ...tokens,
    });
  });

  app.post('/v1/auth/login', async (req, reply) => {
    const parsed = loginSchema.safeParse(req.body);
    if (!parsed.success) {
      return reply.code(400).send({ error: 'Invalid login payload' });
    }
    const { email, password, deviceId, deviceName } = parsed.data;
    const user = stmtFindUser.get(email) as
      | { id: number; email: string; password_hash: string; password_salt: string; display_name: string }
      | undefined;
    if (!user || !verifyPassword(password, user.password_salt, user.password_hash)) {
      return reply.code(401).send({ error: 'Invalid email or password' });
    }
    stmtUpsertDevice.run(deviceId, user.id, deviceName ?? 'Device', Date.now());
    const tokens = issueTokens(user.id, user.email, deviceId);
    return reply.send({
      user: { id: user.id, email: user.email, displayName: user.display_name },
      ...tokens,
    });
  });

  app.post('/v1/auth/refresh-token', async (req, reply) => {
    const parsed = refreshSchema.safeParse(req.body);
    if (!parsed.success) {
      return reply.code(400).send({ error: 'Invalid refresh payload' });
    }
    const hash = sha256Hex(parsed.data.refreshToken);
    const row = stmtFindRefresh.get(hash) as
      | { token_hash: string; user_id: number; device_id: string; expires_at_ms: number; revoked: number }
      | undefined;
    if (!row || row.revoked === 1 || row.expires_at_ms < Date.now() || row.device_id !== parsed.data.deviceId) {
      return reply.code(401).send({ error: 'Refresh token rejected or expired' });
    }
    const user = db.prepare('SELECT id, email FROM users WHERE id = ?').get(row.user_id) as
      | { id: number; email: string }
      | undefined;
    if (!user) {
      return reply.code(401).send({ error: 'User not found' });
    }
    stmtRevokeRefresh.run(hash);
    return reply.send(issueTokens(user.id, user.email, row.device_id));
  });

  app.post('/v1/auth/logout', { preHandler: requireAuth }, async (req, reply) => {
    const claims = req.authClaims!;
    stmtRevokeDeviceTokens.run(claims.sub, claims.deviceId);
    return reply.send({ status: 'signed_out' });
  });

  // Apple Guideline 5.1.1(v) compliant hard delete & encrypted blob wipe
  app.delete('/v1/users/delete-account', { preHandler: requireAuth }, async (req, reply) => {
    const userId = req.authClaims!.sub;
    const blobs = db.prepare('SELECT blob_uuid FROM file_blobs WHERE user_id = ?').all(userId) as Array<{
      blob_uuid: string;
    }>;
    for (const blob of blobs) {
      const target = path.join(config.blobDir, `${blob.blob_uuid}.enc`);
      if (fs.existsSync(target)) {
        fs.unlinkSync(target);
      }
    }
    db.prepare('DELETE FROM users WHERE id = ?').run(userId);
    return reply.send({ status: 'deleted' });
  });

  // ── Clock-Skew-Proof Sync (monotonic server_seq + HLC LWW) ────────────────
  app.post('/v1/sync/push', { preHandler: requireAuth }, async (req, reply) => {
    const parsed = pushSchema.safeParse(req.body);
    if (!parsed.success) {
      return reply.code(400).send({ error: 'Invalid sync push payload', details: parsed.error.flatten() });
    }
    const userId = req.authClaims!.sub;
    const { deviceId, lastServerSeq, mutations } = parsed.data;
    const acceptedUuids: string[] = [];
    const conflicts: Array<{ entityType: string; entityUuid: string; winnerHlc: string }> = [];
    const nowMs = Date.now();

    db.exec('BEGIN IMMEDIATE');
    try {
      for (const m of mutations) {
        const current = stmtGetEntity.get(userId, m.entityType, m.entityUuid) as
          | {
              payload_json: string;
              hlc_timestamp: string;
              is_deleted: number;
              server_seq: number;
              updated_by_device: string;
            }
          | undefined;

        if (current) {
          // Idempotent exact replay: skip duplicate log entry
          if (current.hlc_timestamp === m.hlcTimestamp && current.payload_json === m.payloadJson) {
            acceptedUuids.push(m.entityUuid);
            continue;
          }
          const cmp = compareHlc(m.hlcTimestamp, current.hlc_timestamp);
          if (cmp < 0) {
            conflicts.push({
              entityType: m.entityType,
              entityUuid: m.entityUuid,
              winnerHlc: current.hlc_timestamp,
            });
            continue;
          }
        }

        const logRes = stmtInsertLog.run(
          userId,
          m.entityType,
          m.entityUuid,
          m.payloadJson,
          m.hlcTimestamp,
          m.isDeleted ? 1 : 0,
          deviceId,
          nowMs,
        );
        const seq = Number(logRes.lastInsertRowid);
        stmtUpsertEntity.run(
          userId,
          m.entityType,
          m.entityUuid,
          m.payloadJson,
          m.hlcTimestamp,
          m.isDeleted ? 1 : 0,
          seq,
          deviceId,
        );
        acceptedUuids.push(m.entityUuid);
      }
      db.exec('COMMIT');
    } catch (err) {
      db.exec('ROLLBACK');
      throw err;
    }

    const remoteDeltas = stmtPullLog.all(userId, lastServerSeq, 500) as Array<Record<string, unknown>>;
    const seqRow = stmtLatestSeq.get(userId) as { latest: number };
    return reply.send({
      newServerSeq: seqRow.latest,
      acceptedUuids,
      conflicts,
      remoteDeltas: remoteDeltas.map((r) => ({
        serverSeq: r.server_seq,
        entityType: r.entity_type,
        entityUuid: r.entity_uuid,
        payloadJson: r.payload_json,
        hlcTimestamp: r.hlc_timestamp,
        isDeleted: r.is_deleted === 1,
        updatedByDevice: r.updated_by_device,
      })),
    });
  });

  app.get('/v1/sync/pull', { preHandler: requireAuth }, async (req, reply) => {
    const query = req.query as { since_seq?: string; limit?: string };
    const sinceSeq = Math.max(0, Number.parseInt(query.since_seq ?? '0', 10) || 0);
    const limit = Math.min(1000, Math.max(1, Number.parseInt(query.limit ?? '500', 10) || 500));
    const userId = req.authClaims!.sub;

    const deltas = stmtPullLog.all(userId, sinceSeq, limit) as Array<Record<string, unknown>>;
    const seqRow = stmtLatestSeq.get(userId) as { latest: number };
    return reply.send({
      latestSeq: seqRow.latest,
      deltas: deltas.map((r) => ({
        serverSeq: r.server_seq,
        entityType: r.entity_type,
        entityUuid: r.entity_uuid,
        payloadJson: r.payload_json,
        hlcTimestamp: r.hlc_timestamp,
        isDeleted: r.is_deleted === 1,
        updatedByDevice: r.updated_by_device,
      })),
    });
  });

  // ── Encrypted Ciphertext Blobs ────────────────────────────────────────────
  app.put('/v1/files/:blobUuid', { preHandler: requireAuth }, async (req, reply) => {
    const { blobUuid } = req.params as { blobUuid: string };
    if (!UUID_REGEX.test(blobUuid)) {
      return reply.code(400).send({ error: 'Invalid blob identifier' });
    }
    const buf = req.body;
    if (!Buffer.isBuffer(buf) || buf.length === 0) {
      return reply.code(400).send({ error: 'Expected non-empty application/octet-stream body' });
    }
    if (buf.length > config.maxBlobBytes) {
      return reply.code(413).send({ error: 'Encrypted file exceeds maximum size limit' });
    }

    const userId = req.authClaims!.sub;
    const existing = db.prepare('SELECT user_id FROM file_blobs WHERE blob_uuid = ?').get(blobUuid) as
      | { user_id: number }
      | undefined;
    if (existing && existing.user_id !== userId) {
      return reply.code(403).send({ error: 'Forbidden' });
    }

    const filePath = path.join(config.blobDir, `${blobUuid}.enc`);
    fs.writeFileSync(filePath, buf);
    const digest = sha256Hex(buf);
    db.prepare(
      `INSERT INTO file_blobs (blob_uuid, user_id, mime_type, byte_size, sha256_hex, created_at_ms)
       VALUES (?, ?, 'application/octet-stream', ?, ?, ?)
       ON CONFLICT(blob_uuid) DO UPDATE SET byte_size = excluded.byte_size, sha256_hex = excluded.sha256_hex`,
    ).run(blobUuid, userId, buf.length, digest, Date.now());

    return reply.code(201).send({ blobUuid, byteSize: buf.length, sha256: digest });
  });

  app.get('/v1/files/:blobUuid', { preHandler: requireAuth }, async (req, reply) => {
    const { blobUuid } = req.params as { blobUuid: string };
    if (!UUID_REGEX.test(blobUuid)) {
      return reply.code(400).send({ error: 'Invalid blob identifier' });
    }
    const userId = req.authClaims!.sub;
    const row = db.prepare('SELECT user_id FROM file_blobs WHERE blob_uuid = ?').get(blobUuid) as
      | { user_id: number }
      | undefined;
    if (!row) {
      return reply.code(404).send({ error: 'Blob not found' });
    }
    if (row.user_id !== userId) {
      return reply.code(403).send({ error: 'Forbidden' });
    }
    const filePath = path.join(config.blobDir, `${blobUuid}.enc`);
    if (!fs.existsSync(filePath)) {
      return reply.code(404).send({ error: 'Blob file missing' });
    }
    return reply.type('application/octet-stream').send(fs.readFileSync(filePath));
  });

  // ── Hot SQLite Backup ─────────────────────────────────────────────────────
  app.post('/v1/admin/backup', { preHandler: requireAuth }, async (_req, reply) => {
    if (config.dbPath === ':memory:') {
      return reply.send({ status: 'skipped_in_memory' });
    }
    const backupFile = createHotBackup(db, config.backupDir);
    return reply.send({ status: 'ok', backupFile });
  });

  app.addHook('onClose', async () => {
    db.close();
  });

  return { app, db, config, pairingToken };
}
