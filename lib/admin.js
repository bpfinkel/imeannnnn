import crypto from 'crypto';
const secret = () => process.env.ADMIN_SECRET || process.env.ADMIN_PASSCODE || '';
export const signAdmin = () =>
  crypto.createHmac('sha256', secret()).update('bryan-admin').digest('hex');
export function isAdmin(req) {
  if (!process.env.ADMIN_PASSCODE) return false;
  const cookie = req.headers.get('cookie') || '';
  const match = cookie.match(/(?:^|;\s*)imdb_admin=([^;]+)/);
  if (!match) return false;
  const expected = signAdmin();
  return match[1].length === expected.length &&
    crypto.timingSafeEqual(Buffer.from(match[1]), Buffer.from(expected));
}
// Simple per-IP rate limit (in-memory; resets on redeploy / per instance).
const hits = new Map();
export function rateLimited(req, limit = 20, windowMs = 10 * 60 * 1000) {
  const ip = (req.headers.get('x-forwarded-for') || 'local').split(',')[0].trim();
  const now = Date.now();
  const arr = (hits.get(ip) || []).filter((t) => now - t < windowMs);
  arr.push(now); hits.set(ip, arr);
  return arr.length > limit;
}
export const clean = (v, max) => String(v ?? '').trim().slice(0, max);
