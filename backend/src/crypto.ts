import { createHash, createHmac, randomBytes, scryptSync, timingSafeEqual } from 'node:crypto';

export function hashPassword(password: string, saltHex?: string): { hash: string; salt: string } {
  const salt = saltHex ?? randomBytes(16).toString('hex');
  const derived = scryptSync(password, salt, 64).toString('hex');
  return { hash: derived, salt };
}

export function verifyPassword(password: string, saltHex: string, expectedHashHex: string): boolean {
  const candidate = scryptSync(password, saltHex, 64);
  const expected = Buffer.from(expectedHashHex, 'hex');
  if (candidate.length !== expected.length) return false;
  return timingSafeEqual(candidate, expected);
}

export function sha256Hex(input: string | Buffer): string {
  return createHash('sha256').update(input).digest('hex');
}

export function randomToken(bytes = 32): string {
  return randomBytes(bytes).toString('base64url');
}

export interface JwtClaims {
  sub: number;
  email: string;
  deviceId: string;
  iat: number;
  exp: number;
}

function base64UrlEncode(input: string | Buffer): string {
  return Buffer.from(input).toString('base64url');
}

export function signJwt(claims: Omit<JwtClaims, 'iat' | 'exp'>, secret: string, ttlSec: number): string {
  const nowSec = Math.floor(Date.now() / 1000);
  const header = base64UrlEncode(JSON.stringify({ alg: 'HS256', typ: 'JWT' }));
  const payload = base64UrlEncode(JSON.stringify({ ...claims, iat: nowSec, exp: nowSec + ttlSec }));
  const signature = createHmac('sha256', secret).update(`${header}.${payload}`).digest('base64url');
  return `${header}.${payload}.${signature}`;
}

export function verifyJwt(token: string, secret: string): JwtClaims | null {
  const parts = token.split('.');
  if (parts.length !== 3) return null;
  const [header, payload, signature] = parts;
  const expected = createHmac('sha256', secret).update(`${header}.${payload}`).digest('base64url');
  const sigBuf = Buffer.from(signature);
  const expBuf = Buffer.from(expected);
  if (sigBuf.length !== expBuf.length || !timingSafeEqual(sigBuf, expBuf)) {
    return null;
  }
  try {
    const claims = JSON.parse(Buffer.from(payload, 'base64url').toString('utf8')) as JwtClaims;
    if (typeof claims.exp !== 'number' || claims.exp <= Math.floor(Date.now() / 1000)) {
      return null;
    }
    return claims;
  } catch {
    return null;
  }
}

/**
 * Deterministic Hybrid Logical Clock comparator.
 * Format: "<wallTimeMs>:<logicalCounter>:<nodeId>"
 * Returns > 0 if `a` wins over `b`, < 0 if `b` wins over `a`, 0 if equal.
 */
export function compareHlc(a: string, b: string): number {
  const [aWallRaw = '0', aCntRaw = '0', aNode = ''] = a.split(':');
  const [bWallRaw = '0', bCntRaw = '0', bNode = ''] = b.split(':');
  const aWall = Number(aWallRaw) || 0;
  const bWall = Number(bWallRaw) || 0;
  if (aWall !== bWall) return aWall - bWall;
  const aCnt = Number(aCntRaw) || 0;
  const bCnt = Number(bCntRaw) || 0;
  if (aCnt !== bCnt) return aCnt - bCnt;
  return aNode.localeCompare(bNode);
}
