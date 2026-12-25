import os from 'node:os';

export function detectLanIps(): string[] {
  const interfaces = os.networkInterfaces();
  const ips: string[] = [];
  for (const entries of Object.values(interfaces)) {
    if (!entries) continue;
    for (const entry of entries) {
      if (entry.family === 'IPv4' && !entry.internal) {
        ips.push(entry.address);
      }
    }
  }
  return ips;
}

export function buildPairingPayload(port: number, token: string): {
  url: string;
  lanUrls: string[];
  pairingToken: string;
} {
  const ips = detectLanIps();
  const primary = ips[0] ?? '127.0.0.1';
  return {
    url: `http://${primary}:${port}/v1`,
    lanUrls: ips.map((ip) => `http://${ip}:${port}/v1`),
    pairingToken: token,
  };
}
