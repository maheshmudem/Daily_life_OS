import { afterEach, beforeEach, describe, expect, it } from 'vitest';
import { buildApp, type BuiltApp } from '../src/app.js';

const RESET_PROOF = 'f'.repeat(64);
const WRONG_PROOF = '0'.repeat(64);

describe('Account System — Join Code, Lockout, Recovery, Change Password, Profile & Sessions', () => {
  let ctx: BuiltApp;

  beforeEach(async () => {
    ctx = await buildApp({ dataDir: ':memory:', dbPath: ':memory:' });
  });

  afterEach(async () => {
    await ctx.app.close();
  });

  it('requires a valid join code to register and never exposes it on /v1/health', async () => {
    const health = await ctx.app.inject({ method: 'GET', url: '/v1/health' });
    expect(health.statusCode).toBe(200);
    const body = health.json() as Record<string, unknown>;
    expect(body.requiresJoinCode).toBe(true);
    expect(JSON.stringify(body)).not.toContain(ctx.joinCode);

    const wrongCode = await ctx.app.inject({
      method: 'POST',
      url: '/v1/auth/register',
      payload: {
        email: 'new@home.lan',
        password: 'StrongPassword!1',
        deviceId: 'dev-1',
        joinCode: 'ZZZ-999',
        resetProof: RESET_PROOF,
      },
    });
    expect(wrongCode.statusCode).toBe(403);
    expect(wrongCode.json().code).toBe('INVALID_JOIN_CODE');

    // Normalized case & missing hyphen still accepted
    const stripped = ctx.joinCode.replace('-', '').toLowerCase();
    const ok = await ctx.app.inject({
      method: 'POST',
      url: '/v1/auth/register',
      payload: {
        email: 'new@home.lan',
        password: 'StrongPassword!1',
        displayName: 'Mahesh',
        deviceId: 'dev-1',
        deviceName: 'Pixel 8',
        platform: 'Android',
        joinCode: stripped,
        resetProof: RESET_PROOF,
      },
    });
    expect(ok.statusCode).toBe(201);
  });

  it('locks account for 15 minutes after 5 failed passwords and unlocks after window expires', async () => {
    await ctx.app.inject({
      method: 'POST',
      url: '/v1/auth/register',
      payload: {
        email: 'lock@home.lan',
        password: 'RightPassword!1',
        deviceId: 'dev-1',
        joinCode: ctx.joinCode,
        resetProof: RESET_PROOF,
      },
    });

    // Attempts 1..4 return 401 with identical error text to unknown email
    for (let i = 0; i < 4; i++) {
      const res = await ctx.app.inject({
        method: 'POST',
        url: '/v1/auth/login',
        payload: {
          email: 'lock@home.lan',
          password: 'WrongPassword!',
          deviceId: 'dev-1',
        },
      });
      expect(res.statusCode).toBe(401);
      expect(res.json().error).toBe('Email or password does not match.');
    }

    const unknownEmail = await ctx.app.inject({
      method: 'POST',
      url: '/v1/auth/login',
      payload: {
        email: 'nobody@home.lan',
        password: 'WrongPassword!',
        deviceId: 'dev-1',
      },
    });
    expect(unknownEmail.statusCode).toBe(401);
    expect(unknownEmail.json().error).toBe('Email or password does not match.');

    // Attempt 5 triggers 423 lockout
    const fifth = await ctx.app.inject({
      method: 'POST',
      url: '/v1/auth/login',
      payload: {
        email: 'lock@home.lan',
        password: 'WrongPassword!',
        deviceId: 'dev-1',
      },
    });
    expect(fifth.statusCode).toBe(423);
    expect(fifth.json().code).toBe('ACCOUNT_LOCKED');

    // Even the correct password is blocked while locked
    const whileLocked = await ctx.app.inject({
      method: 'POST',
      url: '/v1/auth/login',
      payload: {
        email: 'lock@home.lan',
        password: 'RightPassword!1',
        deviceId: 'dev-1',
      },
    });
    expect(whileLocked.statusCode).toBe(423);

    // Expire lockout window -> login succeeds again
    ctx.db
      .prepare('UPDATE users SET locked_until_ms = ? WHERE email = ?')
      .run(Date.now() - 1000, 'lock@home.lan');

    const afterWindow = await ctx.app.inject({
      method: 'POST',
      url: '/v1/auth/login',
      payload: {
        email: 'lock@home.lan',
        password: 'RightPassword!1',
        deviceId: 'dev-1',
      },
    });
    expect(afterWindow.statusCode).toBe(200);
  });

  it('resets password with valid resetProof, clears lockout, and revokes every session', async () => {
    const reg = await ctx.app.inject({
      method: 'POST',
      url: '/v1/auth/register',
      payload: {
        email: 'recover@home.lan',
        password: 'OldPassword!1',
        deviceId: 'dev-a',
        joinCode: ctx.joinCode,
        resetProof: RESET_PROOF,
      },
    });
    const { accessToken: tokenA, refreshToken: refreshA } = reg.json() as {
      accessToken: string;
      refreshToken: string;
    };

    // Wrong proof fails
    const badReset = await ctx.app.inject({
      method: 'POST',
      url: '/v1/auth/reset-password',
      payload: {
        email: 'recover@home.lan',
        resetProof: WRONG_PROOF,
        newPassword: 'NewPassword!2',
      },
    });
    expect(badReset.statusCode).toBe(401);

    // Right proof resets password & revokes existing sessions
    const okReset = await ctx.app.inject({
      method: 'POST',
      url: '/v1/auth/reset-password',
      payload: {
        email: 'recover@home.lan',
        resetProof: RESET_PROOF,
        newPassword: 'NewPassword!2',
      },
    });
    expect(okReset.statusCode).toBe(200);

    // Old access and refresh tokens are immediately rejected
    const staleMe = await ctx.app.inject({
      method: 'GET',
      url: '/v1/users/me',
      headers: { authorization: `Bearer ${tokenA}` },
    });
    expect(staleMe.statusCode).toBe(401);

    const staleRefresh = await ctx.app.inject({
      method: 'POST',
      url: '/v1/auth/refresh-token',
      payload: { refreshToken: refreshA, deviceId: 'dev-a' },
    });
    expect(staleRefresh.statusCode).toBe(401);

    // Login succeeds with new password
    const loginNew = await ctx.app.inject({
      method: 'POST',
      url: '/v1/auth/login',
      payload: {
        email: 'recover@home.lan',
        password: 'NewPassword!2',
        deviceId: 'dev-b',
      },
    });
    expect(loginNew.statusCode).toBe(200);
  });

  it('changes password while keeping current device signed in and revoking other devices', async () => {
    const regA = await ctx.app.inject({
      method: 'POST',
      url: '/v1/auth/register',
      payload: {
        email: 'multi@home.lan',
        password: 'PasswordOne!1',
        deviceId: 'dev-a',
        deviceName: 'Pixel 8',
        platform: 'Android',
        joinCode: ctx.joinCode,
        resetProof: RESET_PROOF,
      },
    });
    const tokenA = (regA.json() as { accessToken: string }).accessToken;

    const loginB = await ctx.app.inject({
      method: 'POST',
      url: '/v1/auth/login',
      payload: {
        email: 'multi@home.lan',
        password: 'PasswordOne!1',
        deviceId: 'dev-b',
        deviceName: 'Work Laptop',
        platform: 'Windows',
      },
    });
    const tokenB = (loginB.json() as { accessToken: string }).accessToken;

    const change = await ctx.app.inject({
      method: 'POST',
      url: '/v1/auth/change-password',
      headers: { authorization: `Bearer ${tokenA}` },
      payload: {
        currentPassword: 'PasswordOne!1',
        newPassword: 'PasswordTwo!2',
      },
    });
    expect(change.statusCode).toBe(200);

    // Device A stays signed in
    const meA = await ctx.app.inject({
      method: 'GET',
      url: '/v1/users/me',
      headers: { authorization: `Bearer ${tokenA}` },
    });
    expect(meA.statusCode).toBe(200);

    // Device B is signed out immediately
    const meB = await ctx.app.inject({
      method: 'GET',
      url: '/v1/users/me',
      headers: { authorization: `Bearer ${tokenB}` },
    });
    expect(meB.statusCode).toBe(401);
  });

  it('updates profile, lists active sessions, and revokes a device remotely', async () => {
    const regA = await ctx.app.inject({
      method: 'POST',
      url: '/v1/auth/register',
      payload: {
        email: 'sessions@home.lan',
        password: 'StrongPassword!1',
        displayName: 'Old Name',
        deviceId: 'dev-a',
        deviceName: 'Pixel 8',
        platform: 'Android',
        joinCode: ctx.joinCode,
        resetProof: RESET_PROOF,
      },
    });
    const tokenA = (regA.json() as { accessToken: string }).accessToken;

    const loginB = await ctx.app.inject({
      method: 'POST',
      url: '/v1/auth/login',
      payload: {
        email: 'sessions@home.lan',
        password: 'StrongPassword!1',
        deviceId: 'dev-b',
        deviceName: 'Tablet',
        platform: 'Android',
      },
    });
    const tokenB = (loginB.json() as { accessToken: string }).accessToken;

    // PATCH /v1/users/me
    const patched = await ctx.app.inject({
      method: 'PATCH',
      url: '/v1/users/me',
      headers: { authorization: `Bearer ${tokenA}` },
      payload: { displayName: 'Mahesh K' },
    });
    expect(patched.statusCode).toBe(200);
    expect(patched.json().displayName).toBe('Mahesh K');

    // GET /v1/auth/sessions lists both devices
    const list1 = await ctx.app.inject({
      method: 'GET',
      url: '/v1/auth/sessions',
      headers: { authorization: `Bearer ${tokenA}` },
    });
    expect(list1.statusCode).toBe(200);
    const sessions1 = list1.json().sessions as Array<{
      deviceId: string;
      isCurrent: boolean;
      platform: string;
    }>;
    expect(sessions1).toHaveLength(2);
    expect(sessions1.find((s) => s.deviceId === 'dev-a')?.isCurrent).toBe(true);
    expect(sessions1.find((s) => s.deviceId === 'dev-b')?.isCurrent).toBe(false);

    // Revoke dev-b remotely from dev-a
    const rev = await ctx.app.inject({
      method: 'DELETE',
      url: '/v1/auth/sessions/dev-b',
      headers: { authorization: `Bearer ${tokenA}` },
    });
    expect(rev.statusCode).toBe(200);

    // dev-b is immediately rejected
    const meB = await ctx.app.inject({
      method: 'GET',
      url: '/v1/users/me',
      headers: { authorization: `Bearer ${tokenB}` },
    });
    expect(meB.statusCode).toBe(401);

    // Sessions list now only shows dev-a
    const list2 = await ctx.app.inject({
      method: 'GET',
      url: '/v1/auth/sessions',
      headers: { authorization: `Bearer ${tokenA}` },
    });
    expect(list2.json().sessions).toHaveLength(1);
  });
});
