import { afterEach, beforeEach, describe, expect, it } from 'vitest';
import { buildApp, type BuiltApp } from '../src/app.js';

describe('Clock-Skew-Proof Sync (monotonic server_seq + HLC LWW)', () => {
  let ctx: BuiltApp;
  let tokenA: string;
  let tokenB: string;

  beforeEach(async () => {
    ctx = await buildApp({ dataDir: ':memory:', dbPath: ':memory:' });
    const reg = await ctx.app.inject({
      method: 'POST',
      url: '/v1/auth/register',
      payload: {
        email: 'sync@local.test',
        password: 'StrongPassword!99',
        deviceId: 'device-a',
        joinCode: ctx.joinCode,
        resetProof: '9'.repeat(64),
      },
    });
    tokenA = (reg.json() as { accessToken: string }).accessToken;

    const loginB = await ctx.app.inject({
      method: 'POST',
      url: '/v1/auth/login',
      payload: {
        email: 'sync@local.test',
        password: 'StrongPassword!99',
        deviceId: 'device-b',
      },
    });
    tokenB = (loginB.json() as { accessToken: string }).accessToken;
  });

  afterEach(async () => {
    await ctx.app.close();
  });

  it('resolves offline conflicts via HLC, handles tombstones, and ignores client clock skew on pull', async () => {
    // Device A creates a note with newer HLC
    const pushA = await ctx.app.inject({
      method: 'POST',
      url: '/v1/sync/push',
      headers: { authorization: `Bearer ${tokenA}` },
      payload: {
        deviceId: 'device-a',
        lastServerSeq: 0,
        mutations: [
          {
            entityType: 'note',
            entityUuid: 'note-uuid-1',
            payloadJson: JSON.stringify({ title: 'From A (Newer)' }),
            hlcTimestamp: '2000:0:device-a',
            isDeleted: false,
          },
        ],
      },
    });
    expect(pushA.statusCode).toBe(200);
    expect(pushA.json().acceptedUuids).toEqual(['note-uuid-1']);
    const seq1 = pushA.json().newServerSeq as number;
    expect(seq1).toBeGreaterThan(0);

    // Idempotent retry produces no duplicate sequence
    const retryA = await ctx.app.inject({
      method: 'POST',
      url: '/v1/sync/push',
      headers: { authorization: `Bearer ${tokenA}` },
      payload: {
        deviceId: 'device-a',
        lastServerSeq: seq1,
        mutations: [
          {
            entityType: 'note',
            entityUuid: 'note-uuid-1',
            payloadJson: JSON.stringify({ title: 'From A (Newer)' }),
            hlcTimestamp: '2000:0:device-a',
            isDeleted: false,
          },
        ],
      },
    });
    expect(retryA.json().newServerSeq).toBe(seq1);

    // Device B (clock behind at wall=1500) attempts stale overwrite -> conflict, A wins!
    const pushB = await ctx.app.inject({
      method: 'POST',
      url: '/v1/sync/push',
      headers: { authorization: `Bearer ${tokenB}` },
      payload: {
        deviceId: 'device-b',
        lastServerSeq: 0,
        mutations: [
          {
            entityType: 'note',
            entityUuid: 'note-uuid-1',
            payloadJson: JSON.stringify({ title: 'From B (Stale)' }),
            hlcTimestamp: '1500:0:device-b',
            isDeleted: false,
          },
        ],
      },
    });
    expect(pushB.json().conflicts).toHaveLength(1);
    expect(pushB.json().conflicts[0].winnerHlc).toBe('2000:0:device-a');
    expect(pushB.json().remoteDeltas[0].payloadJson).toContain('From A (Newer)');

    // Device B pushes a newer tombstone delete -> accepted & pulled by A
    const delB = await ctx.app.inject({
      method: 'POST',
      url: '/v1/sync/push',
      headers: { authorization: `Bearer ${tokenB}` },
      payload: {
        deviceId: 'device-b',
        lastServerSeq: seq1,
        mutations: [
          {
            entityType: 'note',
            entityUuid: 'note-uuid-1',
            payloadJson: '{}',
            hlcTimestamp: '2500:0:device-b',
            isDeleted: true,
          },
        ],
      },
    });
    expect(delB.json().acceptedUuids).toEqual(['note-uuid-1']);

    const pullA = await ctx.app.inject({
      method: 'GET',
      url: `/v1/sync/pull?since_seq=${seq1}`,
      headers: { authorization: `Bearer ${tokenA}` },
    });
    expect(pullA.statusCode).toBe(200);
    const deltas = pullA.json().deltas as Array<{ isDeleted: boolean; entityUuid: string }>;
    expect(deltas).toHaveLength(1);
    expect(deltas[0]).toMatchObject({ entityUuid: 'note-uuid-1', isDeleted: true });
  });
});
