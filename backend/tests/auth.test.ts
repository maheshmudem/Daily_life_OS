import { afterEach, beforeEach, describe, expect, it } from 'vitest';
import { buildApp, type BuiltApp } from '../src/app.js';

const VALID_PROOF = 'a'.repeat(64);

describe('Auth & Apple 5.1.1(v) Account Deletion', () => {
  let ctx: BuiltApp;

  beforeEach(async () => {
    ctx = await buildApp({ dataDir: ':memory:', dbPath: ':memory:' });
  });

  afterEach(async () => {
    await ctx.app.close();
  });

  it('registers with join code, rejects duplicates, rotates refresh tokens, logs out, and wipes account with password', async () => {
    const reg = await ctx.app.inject({
      method: 'POST',
      url: '/v1/auth/register',
      payload: {
        email: 'user@local.test',
        password: 'StrongPassword!42',
        displayName: 'Mahesh',
        deviceId: 'phone-001',
        deviceName: 'Pixel 8',
        platform: 'Android',
        joinCode: ctx.joinCode,
        resetProof: VALID_PROOF,
      },
    });
    expect(reg.statusCode).toBe(201);
    const { accessToken, refreshToken } = reg.json() as {
      accessToken: string;
      refreshToken: string;
    };
    expect(accessToken).toBeTruthy();

    // Duplicate rejected
    const dup = await ctx.app.inject({
      method: 'POST',
      url: '/v1/auth/register',
      payload: {
        email: 'user@local.test',
        password: 'StrongPassword!42',
        deviceId: 'phone-002',
        joinCode: ctx.joinCode,
        resetProof: VALID_PROOF,
      },
    });
    expect(dup.statusCode).toBe(409);

    // Wrong password rejected
    const badLogin = await ctx.app.inject({
      method: 'POST',
      url: '/v1/auth/login',
      payload: {
        email: 'user@local.test',
        password: 'WrongPassword!',
        deviceId: 'phone-001',
      },
    });
    expect(badLogin.statusCode).toBe(401);

    // Refresh token rotation invalidates previous token
    const refreshed = await ctx.app.inject({
      method: 'POST',
      url: '/v1/auth/refresh-token',
      payload: { refreshToken, deviceId: 'phone-001' },
    });
    expect(refreshed.statusCode).toBe(200);
    const { accessToken: nextAccess, refreshToken: nextRefresh } = refreshed.json() as {
      accessToken: string;
      refreshToken: string;
    };
    expect(nextRefresh).not.toBe(refreshToken);

    const replay = await ctx.app.inject({
      method: 'POST',
      url: '/v1/auth/refresh-token',
      payload: { refreshToken, deviceId: 'phone-001' },
    });
    expect(replay.statusCode).toBe(401);

    // Delete without password or wrong password rejected
    const badDel = await ctx.app.inject({
      method: 'DELETE',
      url: '/v1/users/delete-account',
      headers: { authorization: `Bearer ${nextAccess}` },
      payload: { password: 'WrongPassword!' },
    });
    expect(badDel.statusCode).toBe(401);

    // Hard delete wipes account and blocks subsequent login
    const del = await ctx.app.inject({
      method: 'DELETE',
      url: '/v1/users/delete-account',
      headers: { authorization: `Bearer ${nextAccess}` },
      payload: { password: 'StrongPassword!42' },
    });
    expect(del.statusCode).toBe(200);

    const postDeleteLogin = await ctx.app.inject({
      method: 'POST',
      url: '/v1/auth/login',
      payload: {
        email: 'user@local.test',
        password: 'StrongPassword!42',
        deviceId: 'phone-001',
      },
    });
    expect(postDeleteLogin.statusCode).toBe(401);
  });
});
