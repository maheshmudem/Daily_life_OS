# Daily Life OS — Local SQLite WAL Sync Backend

Self-contained sync & encrypted blob server built with **Node.js 24**, **Fastify**, **TypeScript**, and Node's built-in **`node:sqlite`** (`WAL` mode). **Zero PostgreSQL. Zero external cloud databases.**

## Run locally

```powershell
cd backend
npm.cmd install
npm.cmd run build
npm.cmd test
npm.cmd start
```

The server listens on `http://0.0.0.0:8080/v1`, stores state in `backend/data/dailylifeos_server.sqlite` (`WAL` mode + daily `VACUUM INTO` hot backups in `backend/data/backups/`), and stores opaque encrypted receipt/warranty blobs in `backend/data/vault_blobs/`.

On startup, it prints your LAN URLs and a one-time pairing token so phones on the **same Wi-Fi** can pair directly. Away from home, the Flutter app continues working 100% offline via Drift SQLite and catches up on reconnect.

## Measured local benchmark (`npm.cmd run bench`)

Measured on this workstation (`node v24.14.0`, Fastify `5.x`, native `node:sqlite` WAL, single-process sequential `app.inject`):

| Metric | Measured Result | Section 5C Budget |
| :--- | :--- | :--- |
| 100-row sync push (`POST /v1/sync/push`) | **3.94 ms** | `< 50 ms` |
| 100-row sync pull (`GET /v1/sync/pull`) | **0.95 ms** | `< 50 ms` |
| Sequential pull latency p50 / p95 | **0.41 ms / 0.81 ms** | — |
| Sequential pull throughput (1 client) | **2,146 req/s** | — |
| Process RSS memory | **89.1 MB** | `< 200 MB` |

## API Endpoints

- `GET /v1/health` — uptime, WAL status, `latestSeq`, LAN pairing payload
- `POST /v1/auth/register`, `/login`, `/refresh-token`, `/logout`
- `DELETE /v1/users/delete-account` — Apple 5.1.1(v) compliant hard wipe of user rows, sync log, and encrypted blobs on disk
- `POST /v1/sync/push` — atomic `BEGIN IMMEDIATE`, Hybrid Logical Clock LWW conflict resolution, monotonic `server_seq`
- `GET /v1/sync/pull?since_seq=N&limit=500` — clock-skew-proof delta pull
- `PUT /v1/files/:blobUuid` & `GET /v1/files/:blobUuid` — opaque encrypted ciphertext blob storage (zero server-side decryption)
- `POST /v1/admin/backup` — trigger an immediate hot SQLite `VACUUM INTO` snapshot

## Tests

```powershell
npm.cmd test
```

- `tests/auth.test.ts` — registration, duplicate reject, password check, rotating refresh tokens, hard account wipe
- `tests/sync_conflict.test.ts` — HLC LWW conflict winner, idempotent retries, tombstones, clock-skew-proof `since_seq` pull
- `tests/files.test.ts` — ciphertext round-trip, cross-user isolation, path-traversal guard, delete-account blob cleanup
