import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { performance } from 'node:perf_hooks';
import { buildApp } from './app.js';

const tmpDir = fs.mkdtempSync(path.join(os.tmpdir(), 'dlos-bench-'));
const { app } = await buildApp({ dataDir: tmpDir });

const reg = await app.inject({
  method: 'POST',
  url: '/v1/auth/register',
  payload: {
    email: 'bench@local.test',
    password: 'StrongPassword!99',
    deviceId: 'bench-device-1',
  },
});
const { accessToken } = reg.json() as { accessToken: string };
const headers = { authorization: `Bearer ${accessToken}` };

// 100-row push benchmark (master plan Section 5C budget: <50 ms)
const mutations = Array.from({ length: 100 }, (_, i) => ({
  entityType: 'transaction',
  entityUuid: `tx-bench-${i}`,
  payloadJson: JSON.stringify({ title: `Item ${i}`, amount: 120 + i }),
  hlcTimestamp: `${Date.now()}:0:bench-device-1`,
  isDeleted: false,
}));

const pushStart = performance.now();
const pushRes = await app.inject({
  method: 'POST',
  url: '/v1/sync/push',
  headers,
  payload: { deviceId: 'bench-device-1', lastServerSeq: 0, mutations },
});
const pushMs = performance.now() - pushStart;

const pullStart = performance.now();
const pullRes = await app.inject({
  method: 'GET',
  url: '/v1/sync/pull?since_seq=0&limit=500',
  headers,
});
const pullMs = performance.now() - pullStart;

// 200 sequential health/pull requests latency profile
const rounds = 200;
const samples: number[] = [];
for (let i = 0; i < rounds; i++) {
  const t0 = performance.now();
  await app.inject({ method: 'GET', url: '/v1/sync/pull?since_seq=0&limit=500', headers });
  samples.push(performance.now() - t0);
}
samples.sort((a, b) => a - b);
const p50 = samples[Math.floor(rounds * 0.5)]!;
const p95 = samples[Math.floor(rounds * 0.95)]!;
const totalSec = samples.reduce((s, x) => s + x, 0) / 1000;
const rps = Math.round(rounds / totalSec);
const rssMb = (process.memoryUsage().rss / (1024 * 1024)).toFixed(1);

console.log(JSON.stringify({
  pushStatus: pushRes.statusCode,
  push100RowsMs: Number(pushMs.toFixed(2)),
  pullStatus: pullRes.statusCode,
  pull100RowsMs: Number(pullMs.toFixed(2)),
  pullP50Ms: Number(p50.toFixed(2)),
  pullP95Ms: Number(p95.toFixed(2)),
  pullRps: rps,
  rssMb: Number(rssMb),
  nodeVersion: process.version,
}, null, 2));

await app.close();
fs.rmSync(tmpDir, { recursive: true, force: true });
