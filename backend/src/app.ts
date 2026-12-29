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
  generateJoinCode,
  hashPassword,
  randomToken,
  sha256Hex,
  signJwt,
  verifyJoinCode,
  verifyJwt,
  verifyPassword,
  type JwtClaims,
} from './crypto.js';
import { createHotBackup, getOrCreateSetting, openDatabase } from './db/connection.js';
import { buildPairingPayload } from './pairing.js';

const UUID_REGEX = /^[a-zA-Z0-9_-]{8,80}$/;
const MAX_FAILED_LOGINS = 5;
const LOCKOUT_DURATION_MS = 15 * 60 * 1000;

const registerSchema = z.object({
  email: z.string().trim().email().max(180),
  password: z.string().min(8).max(256),
  displayName: z.string().trim().min(1).max(80).optional(),
  deviceId: z.string().min(4).max(100),
  deviceName: z.string().trim().min(1).max(80).optional(),
  platform: z.string().trim().min(1).max(40).optional(),
  joinCode: z.string().trim().min(4).max(32),
  resetProof: z.string().trim().min(32).max(256),
});

const loginSchema = z.object({
  email: z.string().trim().email().max(180),
  password: z.string().min(1).max(256),
  deviceId: z.string().min(4).max(100),
  deviceName: z.string().trim().min(1).max(80).optional(),
  platform: z.string().trim().min(1).max(40).optional(),
});

const refreshSchema = z.object({
  refreshToken: z.string().min(16).max(512),
  deviceId: z.string().min(4).max(100),
});

const resetPasswordSchema = z.object({
  email: z.string().trim().email().max(180),
  resetProof: z.string().trim().min(32).max(256),
  newPassword: z.string().min(8).max(256),
});

const changePasswordSchema = z.object({
  currentPassword: z.string().min(1).max(256),
  newPassword: z.string().min(8).max(256),
});

const updateProfileSchema = z.object({
  displayName: z.string().trim().min(1).max(80),
});

const deleteAccountSchema = z.object({
  password: z.string().min(1).max(256),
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
  joinCode: string;
}

declare module 'fastify' {
  interface FastifyRequest {
    authClaims?: JwtClaims;
  }
}

export async function buildApp(overrides: Partial<ServerConfig> = {}): Promise<BuiltApp> {
  const baseConfig = loadConfig(overrides);
  const db = openDatabase(baseConfig.dbPath);

  // Persist JWT secret and join code across server restarts unless explicitly overridden
  const jwtSecret =
    overrides.jwtSecret ??
    process.env.JWT_SECRET ??
    getOrCreateSetting(db, 'jwt_secret', () => baseConfig.jwtSecret);
  const config: ServerConfig = { ...baseConfig, jwtSecret };
  const joinCode = getOrCreateSetting(db, 'join_code', generateJoinCode);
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
  const stmtFindUserByEmail = db.prepare(
    `SELECT id, email, password_hash, password_salt, display_name,
            recovery_hash, recovery_salt, failed_logins, locked_until_ms, created_at_ms
     FROM users WHERE email = ?`,
  );
  const stmtFindUserById = db.prepare(
    `SELECT id, email, password_hash, password_salt, display_name, created_at_ms
     FROM users WHERE id = ?`,
  );
  const stmtInsertUser = db.prepare(
    `INSERT INTO users (email, password_hash, password_salt, display_name, recovery_hash, recovery_salt, created_at_ms)
     VALUES (?, ?, ?, ?, ?, ?, ?)`,
  );
  const stmtRecordFailedLogin = db.prepare(
    'UPDATE users SET failed_logins = ?, locked_until_ms = ? WHERE id = ?',
  );
  const stmtClearLoginLockout = db.prepare(
    'UPDATE users SET failed_logins = 0, locked_until_ms = 0 WHERE id = ?',
  );
  const stmtUpdatePassword = db.prepare(
    'UPDATE users SET password_hash = ?, password_salt = ?, failed_logins = 0, locked_until_ms = 0 WHERE id = ?',
  );
  const stmtUpdateDisplayName = db.prepare(
    'UPDATE users SET display_name = ? WHERE id = ?',
  );
  const stmtUpsertDevice = db.prepare(
    `INSERT INTO devices (id, user_id, name, platform, created_at_ms, last_seen_ms)
     VALUES (?, ?, ?, ?, ?, ?)
     ON CONFLICT(id) DO UPDATE SET
       user_id = excluded.user_id,
       name = excluded.name,
       platform = excluded.platform,
       last_seen_ms = excluded.last_seen_ms`,
  );
  const stmtTouchDevice = db.prepare(
    'UPDATE devices SET last_seen_ms = ? WHERE id = ? AND user_id = ?',
  );
  const stmtInsertRefresh = db.prepare(
    `INSERT INTO refresh_tokens (token_hash, user_id, device_id, expires_at_ms, revoked, created_at_ms)
     VALUES (?, ?, ?, ?, 0, ?)`,
  );
  const stmtFindRefresh = db.prepare(
    'SELECT token_hash, user_id, device_id, expires_at_ms, revoked FROM refresh_tokens WHERE token_hash = ?',
  );
  const stmtHasActiveDeviceSession = db.prepare(
    `SELECT 1 AS ok FROM refresh_tokens
     WHERE user_id = ? AND device_id = ? AND revoked = 0 AND expires_at_ms > ?
     LIMIT 1`,
  );
  const stmtRevokeRefresh = db.prepare(
    'UPDATE refresh_tokens SET revoked = 1 WHERE token_hash = ?',
  );
  const stmtRevokeDeviceTokens = db.prepare(
    'UPDATE refresh_tokens SET revoked = 1 WHERE user_id = ? AND device_id = ?',
  );
  const stmtRevokeAllUserTokens = db.prepare(
    'UPDATE refresh_tokens SET revoked = 1 WHERE user_id = ?',
  );
  const stmtRevokeOtherDeviceTokens = db.prepare(
    'UPDATE refresh_tokens SET revoked = 1 WHERE user_id = ? AND device_id != ?',
  );
  const stmtListActiveSessions = db.prepare(
    `SELECT d.id, d.name, d.platform, d.created_at_ms, d.last_seen_ms
     FROM devices d
     WHERE d.user_id = ?
       AND EXISTS (
         SELECT 1 FROM refresh_tokens r
         WHERE r.user_id = d.user_id
           AND r.device_id = d.id
           AND r.revoked = 0
           AND r.expires_at_ms > ?
       )
     ORDER BY d.last_seen_ms DESC`,
  );
  const stmtLatestBackupMs = db.prepare(
    `SELECT MAX(created_at_ms) AS latest_ms FROM file_blobs
     WHERE user_id = ? AND blob_uuid LIKE 'workspace-backup-%'`,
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
    const accessToken = signJwt(
      { sub: userId, email, deviceId },
      config.jwtSecret,
      config.accessTokenTtlSec,
    );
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
      return reply.code(401).send({ error: 'Missing bearer token', code: 'UNAUTHORIZED' });
    }
    const claims = verifyJwt(header.slice(7).trim(), config.jwtSecret);
    if (!claims) {
      return reply
        .code(401)
        .send({ error: 'Invalid or expired access token', code: 'UNAUTHORIZED' });
    }
    const nowMs = Date.now();
    const active = stmtHasActiveDeviceSession.get(claims.sub, claims.deviceId, nowMs);
    if (!active) {
      return reply.code(401).send({
        error: 'This session has been signed out. Sign in again.',
        code: 'SESSION_REVOKED',
      });
    }
    stmtTouchDevice.run(nowMs, claims.deviceId, claims.sub);
    req.authClaims = claims;
  }

  // ── Health ────────────────────────────────────────────────────────────────
  app.get('/v1/health', async () => {
    const walRow = db.prepare('PRAGMA journal_mode').get() as { journal_mode?: string } | undefined;
    const seqRow = stmtGlobalLatestSeq.get() as { latest: number };
    const pair = buildPairingPayload(config.port, pairingToken);
    return {
      status: 'ok',
      version: '1.0.0',
      uptimeSec: Math.round((Date.now() - startedAt) / 1000),
      walMode: walRow?.journal_mode ?? 'memory',
      latestSeq: seqRow.latest,
      requiresJoinCode: true,
      pairing: {
        url: pair.url,
        lanUrls: pair.lanUrls,
      },
    };
  });

  // ── Auth ──────────────────────────────────────────────────────────────────
  app.post('/v1/auth/register', async (req, reply) => {
    const parsed = registerSchema.safeParse(req.body);
    if (!parsed.success) {
      return reply.code(400).send({
        error: 'Please check your email, password (8+ characters), and join code.',
        code: 'VALIDATION_ERROR',
        details: parsed.error.flatten(),
      });
    }
    const {
      email,
      password,
      displayName,
      deviceId,
      deviceName,
      platform,
      joinCode: candidateJoinCode,
      resetProof,
    } = parsed.data;

    if (!verifyJoinCode(candidateJoinCode, joinCode)) {
      return reply.code(403).send({
        error: 'That join code does not match. Check the code shown when the server starts.',
        code: 'INVALID_JOIN_CODE',
      });
    }

    const existing = stmtFindUserByEmail.get(email);
    if (existing) {
      return reply.code(409).send({
        error: 'An account with this email already exists.',
        code: 'EMAIL_ALREADY_EXISTS',
      });
    }

    const { hash, salt } = hashPassword(password);
    const { hash: recoveryHash, salt: recoverySalt } = hashPassword(resetProof);
    const nowMs = Date.now();
    const resolvedName = displayName ?? 'User';
    const info = stmtInsertUser.run(
      email,
      hash,
      salt,
      resolvedName,
      recoveryHash,
      recoverySalt,
      nowMs,
    );
    const userId = Number(info.lastInsertRowid);
    stmtUpsertDevice.run(
      deviceId,
      userId,
      deviceName ?? 'Device',
      platform ?? 'Unknown',
      nowMs,
      nowMs,
    );
    const tokens = issueTokens(userId, email, deviceId);
    return reply.code(201).send({
      user: {
        id: userId,
        email,
        displayName: resolvedName,
        createdAtMs: nowMs,
        lastBackupAtMs: null,
      },
      ...tokens,
    });
  });

  app.post(
    '/v1/auth/login',
    { config: { rateLimit: { max: 10, timeWindow: '1 minute' } } },
    async (req, reply) => {
      const parsed = loginSchema.safeParse(req.body);
      if (!parsed.success) {
        return reply.code(400).send({
          error: 'Enter a valid email and password.',
          code: 'VALIDATION_ERROR',
        });
      }
      const { email, password, deviceId, deviceName, platform } = parsed.data;
      const nowMs = Date.now();
      const user = stmtFindUserByEmail.get(email) as
        | {
            id: number;
            email: string;
            password_hash: string;
            password_salt: string;
            display_name: string;
            failed_logins: number;
            locked_until_ms: number;
            created_at_ms: number;
          }
        | undefined;

      if (user && user.locked_until_ms > nowMs) {
        const minsLeft = Math.max(1, Math.ceil((user.locked_until_ms - nowMs) / 60_000));
        return reply.code(423).send({
          error: `Too many failed attempts. Try again in ${minsLeft} minute${minsLeft === 1 ? '' : 's'}.`,
          code: 'ACCOUNT_LOCKED',
          retryAfterMinutes: minsLeft,
        });
      }

      if (!user || !verifyPassword(password, user.password_salt, user.password_hash)) {
        if (user) {
          const baseCount = user.locked_until_ms > 0 && user.locked_until_ms <= nowMs ? 0 : user.failed_logins;
          const nextFailed = baseCount + 1;
          if (nextFailed >= MAX_FAILED_LOGINS) {
            const lockedUntil = nowMs + LOCKOUT_DURATION_MS;
            stmtRecordFailedLogin.run(nextFailed, lockedUntil, user.id);
            return reply.code(423).send({
              error: 'Too many failed attempts. Try again in 15 minutes.',
              code: 'ACCOUNT_LOCKED',
              retryAfterMinutes: 15,
            });
          }
          stmtRecordFailedLogin.run(nextFailed, 0, user.id);
        }
        return reply.code(401).send({
          error: 'Email or password does not match.',
          code: 'INVALID_CREDENTIALS',
        });
      }

      stmtClearLoginLockout.run(user.id);
      stmtUpsertDevice.run(
        deviceId,
        user.id,
        deviceName ?? 'Device',
        platform ?? 'Unknown',
        nowMs,
        nowMs,
      );
      const tokens = issueTokens(user.id, user.email, deviceId);
      const backupRow = stmtLatestBackupMs.get(user.id) as { latest_ms: number | null } | undefined;
      return reply.send({
        user: {
          id: user.id,
          email: user.email,
          displayName: user.display_name,
          createdAtMs: user.created_at_ms,
          lastBackupAtMs: backupRow?.latest_ms ?? null,
        },
        ...tokens,
      });
    },
  );

  app.post(
    '/v1/auth/reset-password',
    { config: { rateLimit: { max: 5, timeWindow: '1 minute' } } },
    async (req, reply) => {
      const parsed = resetPasswordSchema.safeParse(req.body);
      if (!parsed.success) {
        return reply.code(400).send({
          error: 'Enter your email, full recovery code, and a new password (8+ characters).',
          code: 'VALIDATION_ERROR',
        });
      }
      const { email, resetProof, newPassword } = parsed.data;
      const user = stmtFindUserByEmail.get(email) as
        | {
            id: number;
            recovery_hash: string | null;
            recovery_salt: string | null;
          }
        | undefined;

      if (
        !user ||
        !user.recovery_hash ||
        !user.recovery_salt ||
        !verifyPassword(resetProof, user.recovery_salt, user.recovery_hash)
      ) {
        return reply.code(401).send({
          error: 'That email or recovery code does not match.',
          code: 'INVALID_RECOVERY_CODE',
        });
      }

      const { hash, salt } = hashPassword(newPassword);
      stmtUpdatePassword.run(hash, salt, user.id);
      stmtRevokeAllUserTokens.run(user.id);
      return reply.send({ status: 'password_reset' });
    },
  );

  app.post('/v1/auth/change-password', { preHandler: requireAuth }, async (req, reply) => {
    const parsed = changePasswordSchema.safeParse(req.body);
    if (!parsed.success) {
      return reply.code(400).send({
        error: 'Enter your current password and a new password (8+ characters).',
        code: 'VALIDATION_ERROR',
      });
    }
    const claims = req.authClaims!;
    const user = stmtFindUserById.get(claims.sub) as
      | { id: number; password_hash: string; password_salt: string }
      | undefined;
    if (!user || !verifyPassword(parsed.data.currentPassword, user.password_salt, user.password_hash)) {
      return reply.code(401).send({
        error: 'Your current password does not match.',
        code: 'WRONG_PASSWORD',
      });
    }

    const { hash, salt } = hashPassword(parsed.data.newPassword);
    stmtUpdatePassword.run(hash, salt, user.id);
    stmtRevokeOtherDeviceTokens.run(user.id, claims.deviceId);
    return reply.send({ status: 'password_changed' });
  });

  app.post('/v1/auth/refresh-token', async (req, reply) => {
    const parsed = refreshSchema.safeParse(req.body);
    if (!parsed.success) {
      return reply.code(400).send({ error: 'Invalid refresh payload', code: 'VALIDATION_ERROR' });
    }
    const hash = sha256Hex(parsed.data.refreshToken);
    const row = stmtFindRefresh.get(hash) as
      | { token_hash: string; user_id: number; device_id: string; expires_at_ms: number; revoked: number }
      | undefined;
    if (
      !row ||
      row.revoked === 1 ||
      row.expires_at_ms < Date.now() ||
      row.device_id !== parsed.data.deviceId
    ) {
      return reply.code(401).send({ error: 'Refresh token rejected or expired', code: 'UNAUTHORIZED' });
    }
    const user = db.prepare('SELECT id, email FROM users WHERE id = ?').get(row.user_id) as
      | { id: number; email: string }
      | undefined;
    if (!user) {
      return reply.code(401).send({ error: 'User not found', code: 'UNAUTHORIZED' });
    }
    stmtRevokeRefresh.run(hash);
    return reply.send(issueTokens(user.id, user.email, row.device_id));
  });

  app.post('/v1/auth/logout', { preHandler: requireAuth }, async (req, reply) => {
    const claims = req.authClaims!;
    stmtRevokeDeviceTokens.run(claims.sub, claims.deviceId);
    return reply.send({ status: 'signed_out' });
  });

  // ── Sessions ──────────────────────────────────────────────────────────────
  app.get('/v1/auth/sessions', { preHandler: requireAuth }, async (req, reply) => {
    const claims = req.authClaims!;
    const rows = stmtListActiveSessions.all(claims.sub, Date.now()) as Array<{
      id: string;
      name: string;
      platform: string;
      created_at_ms: number;
      last_seen_ms: number;
    }>;
    return reply.send({
      sessions: rows.map((r) => ({
        deviceId: r.id,
        name: r.name,
        platform: r.platform,
        createdAtMs: r.created_at_ms,
        lastSeenMs: r.last_seen_ms,
        isCurrent: r.id === claims.deviceId,
      })),
    });
  });

  app.delete('/v1/auth/sessions/:deviceId', { preHandler: requireAuth }, async (req, reply) => {
    const claims = req.authClaims!;
    const { deviceId } = req.params as { deviceId: string };
    const existing = db
      .prepare('SELECT id FROM devices WHERE id = ? AND user_id = ?')
      .get(deviceId, claims.sub) as { id: string } | undefined;
    if (!existing) {
      return reply.code(404).send({ error: 'Signed-in device not found.', code: 'NOT_FOUND' });
    }
    stmtRevokeDeviceTokens.run(claims.sub, deviceId);
    return reply.send({ status: 'revoked', deviceId });
  });

  // ── User Profile & Account Deletion ───────────────────────────────────────
  app.get('/v1/users/me', { preHandler: requireAuth }, async (req, reply) => {
    const userId = req.authClaims!.sub;
    const user = stmtFindUserById.get(userId) as
      | { id: number; email: string; display_name: string; created_at_ms: number }
      | undefined;
    if (!user) {
      return reply.code(404).send({ error: 'Account not found.', code: 'NOT_FOUND' });
    }
    const backupRow = stmtLatestBackupMs.get(userId) as { latest_ms: number | null } | undefined;
    return reply.send({
      id: user.id,
      email: user.email,
      displayName: user.display_name,
      createdAtMs: user.created_at_ms,
      lastBackupAtMs: backupRow?.latest_ms ?? null,
    });
  });

  app.patch('/v1/users/me', { preHandler: requireAuth }, async (req, reply) => {
    const parsed = updateProfileSchema.safeParse(req.body);
    if (!parsed.success) {
      return reply.code(400).send({
        error: 'Enter a display name between 1 and 80 characters.',
        code: 'VALIDATION_ERROR',
      });
    }
    const userId = req.authClaims!.sub;
    stmtUpdateDisplayName.run(parsed.data.displayName, userId);
    const user = stmtFindUserById.get(userId) as
      | { id: number; email: string; display_name: string; created_at_ms: number }
      | undefined;
    const backupRow = stmtLatestBackupMs.get(userId) as { latest_ms: number | null } | undefined;
    return reply.send({
      id: user!.id,
      email: user!.email,
      displayName: user!.display_name,
      createdAtMs: user!.created_at_ms,
      lastBackupAtMs: backupRow?.latest_ms ?? null,
    });
  });

  // Apple Guideline 5.1.1(v) compliant hard delete & encrypted blob wipe (password-confirmed)
  app.delete('/v1/users/delete-account', { preHandler: requireAuth }, async (req, reply) => {
    const parsed = deleteAccountSchema.safeParse(req.body);
    if (!parsed.success) {
      return reply.code(400).send({
        error: 'Enter your current password to delete your account.',
        code: 'VALIDATION_ERROR',
      });
    }
    const userId = req.authClaims!.sub;
    const user = stmtFindUserById.get(userId) as
      | { id: number; password_hash: string; password_salt: string }
      | undefined;
    if (!user || !verifyPassword(parsed.data.password, user.password_salt, user.password_hash)) {
      return reply.code(401).send({
        error: 'Your password does not match.',
        code: 'WRONG_PASSWORD',
      });
    }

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
      return reply.code(400).send({ error: 'Invalid blob identifier', code: 'VALIDATION_ERROR' });
    }
    const buf = req.body;
    if (!Buffer.isBuffer(buf) || buf.length === 0) {
      return reply.code(400).send({
        error: 'Expected non-empty application/octet-stream body',
        code: 'VALIDATION_ERROR',
      });
    }
    if (buf.length > config.maxBlobBytes) {
      return reply.code(413).send({
        error: 'Encrypted file exceeds maximum size limit',
        code: 'PAYLOAD_TOO_LARGE',
      });
    }

    const userId = req.authClaims!.sub;
    const existing = db.prepare('SELECT user_id FROM file_blobs WHERE blob_uuid = ?').get(blobUuid) as
      | { user_id: number }
      | undefined;
    if (existing && existing.user_id !== userId) {
      return reply.code(403).send({ error: 'Forbidden', code: 'FORBIDDEN' });
    }

    const nowMs = Date.now();
    const filePath = path.join(config.blobDir, `${blobUuid}.enc`);
    fs.writeFileSync(filePath, buf);
    const digest = sha256Hex(buf);
    db.prepare(
      `INSERT INTO file_blobs (blob_uuid, user_id, mime_type, byte_size, sha256_hex, created_at_ms)
       VALUES (?, ?, 'application/octet-stream', ?, ?, ?)
       ON CONFLICT(blob_uuid) DO UPDATE SET
         byte_size = excluded.byte_size,
         sha256_hex = excluded.sha256_hex,
         created_at_ms = excluded.created_at_ms`,
    ).run(blobUuid, userId, buf.length, digest, nowMs);

    return reply.code(201).send({ blobUuid, byteSize: buf.length, sha256: digest, uploadedAtMs: nowMs });
  });

  app.get('/v1/files/:blobUuid', { preHandler: requireAuth }, async (req, reply) => {
    const { blobUuid } = req.params as { blobUuid: string };
    if (!UUID_REGEX.test(blobUuid)) {
      return reply.code(400).send({ error: 'Invalid blob identifier', code: 'VALIDATION_ERROR' });
    }
    const userId = req.authClaims!.sub;
    const row = db.prepare('SELECT user_id FROM file_blobs WHERE blob_uuid = ?').get(blobUuid) as
      | { user_id: number }
      | undefined;
    if (!row) {
      return reply.code(404).send({ error: 'No backup found on this server yet.', code: 'NOT_FOUND' });
    }
    if (row.user_id !== userId) {
      return reply.code(403).send({ error: 'Forbidden', code: 'FORBIDDEN' });
    }
    const filePath = path.join(config.blobDir, `${blobUuid}.enc`);
    if (!fs.existsSync(filePath)) {
      return reply.code(404).send({ error: 'Backup file missing on server.', code: 'NOT_FOUND' });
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

  return { app, db, config, pairingToken, joinCode };
}
