import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { afterEach, beforeEach, describe, expect, it } from 'vitest';
import { buildApp, type BuiltApp } from '../src/app.js';

describe('Encrypted Ciphertext Blob Storage', () => {
  let tmpDir: string;
  let ctx: BuiltApp;
  let tokenA: string;
  let tokenB: string;

  beforeEach(async () => {
    tmpDir = fs.mkdtempSync(path.join(os.tmpdir(), 'dlos-files-'));
    ctx = await buildApp({ dataDir: tmpDir });

    const a = await ctx.app.inject({
      method: 'POST',
      url: '/v1/auth/register',
      payload: {
        email: 'a@local.test',
        password: 'StrongPassword!1',
        deviceId: 'dev-a',
        joinCode: ctx.joinCode,
        resetProof: '1'.repeat(64),
      },
    });
    tokenA = (a.json() as { accessToken: string }).accessToken;

    const b = await ctx.app.inject({
      method: 'POST',
      url: '/v1/auth/register',
      payload: {
        email: 'b@local.test',
        password: 'StrongPassword!2',
        deviceId: 'dev-b',
        joinCode: ctx.joinCode,
        resetProof: '2'.repeat(64),
      },
    });
    tokenB = (b.json() as { accessToken: string }).accessToken;
  });

  afterEach(async () => {
    await ctx.app.close();
    fs.rmSync(tmpDir, { recursive: true, force: true });
  });

  it('stores opaque ciphertext, isolates users, blocks traversal, and wipes on account delete', async () => {
    const cipherBytes = Buffer.from([0xde, 0xad, 0xbe, 0xef, 0x12, 0x34, 0x56, 0x78]);
    const upload = await ctx.app.inject({
      method: 'PUT',
      url: '/v1/files/receipt-uuid-1234',
      headers: {
        authorization: `Bearer ${tokenA}`,
        'content-type': 'application/octet-stream',
      },
      payload: cipherBytes,
    });
    expect(upload.statusCode).toBe(201);

    // Owner downloads exact ciphertext bytes
    const download = await ctx.app.inject({
      method: 'GET',
      url: '/v1/files/receipt-uuid-1234',
      headers: { authorization: `Bearer ${tokenA}` },
    });
    expect(download.statusCode).toBe(200);
    expect(Buffer.compare(download.rawPayload, cipherBytes)).toBe(0);

    // Cross-user access blocked
    const forbidden = await ctx.app.inject({
      method: 'GET',
      url: '/v1/files/receipt-uuid-1234',
      headers: { authorization: `Bearer ${tokenB}` },
    });
    expect(forbidden.statusCode).toBe(403);

    // Path traversal blocked
    const traversal = await ctx.app.inject({
      method: 'GET',
      url: '/v1/files/..%2F..%2Fsecret',
      headers: { authorization: `Bearer ${tokenA}` },
    });
    expect(traversal.statusCode).toBe(400);

    // Account deletion removes blob file from disk
    const blobFile = path.join(ctx.config.blobDir, 'receipt-uuid-1234.enc');
    expect(fs.existsSync(blobFile)).toBe(true);
    await ctx.app.inject({
      method: 'DELETE',
      url: '/v1/users/delete-account',
      headers: { authorization: `Bearer ${tokenA}` },
      payload: { password: 'StrongPassword!1' },
    });
    expect(fs.existsSync(blobFile)).toBe(false);
  });
});
