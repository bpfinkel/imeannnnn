import { NextResponse } from 'next/server';
import { signAdmin, rateLimited } from '../../../lib/admin';
export async function POST(req) {
  if (rateLimited(req, 10)) return NextResponse.json({ error: 'slow down' }, { status: 429 });
  const { passcode } = await req.json().catch(() => ({}));
  if (!process.env.ADMIN_PASSCODE || passcode !== process.env.ADMIN_PASSCODE)
    return NextResponse.json({ error: 'nope' }, { status: 401 });
  const res = NextResponse.json({ ok: true });
  res.cookies.set('imdb_admin', signAdmin(), { httpOnly: true, sameSite: 'lax', secure: process.env.NODE_ENV === 'production', path: '/', maxAge: 60 * 60 * 24 * 30 });
  return res;
}
