import { buildApp } from './app.js';
import { createHotBackup } from './db/connection.js';
import { buildPairingPayload } from './pairing.js';

const { app, db, config, pairingToken } = await buildApp();

// Daily rolling hot SQLite backup via VACUUM INTO
const backupInterval = setInterval(() => {
  try {
    createHotBackup(db, config.backupDir);
  } catch (err) {
    console.error('[backup] failed:', err);
  }
}, 24 * 60 * 60 * 1000);
backupInterval.unref();

await app.listen({ port: config.port, host: config.host });
const pair = buildPairingPayload(config.port, pairingToken);
console.log(`Daily Life OS SQLite WAL server listening on ${pair.url}`);
console.log('LAN endpoints:', pair.lanUrls.join(', ') || '127.0.0.1 only');
console.log('Pairing token:', pair.pairingToken);
