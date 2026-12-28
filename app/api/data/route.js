import { NextResponse } from 'next/server';
import { loadData } from '../../../lib/supabase';
import { isAdmin } from '../../../lib/admin';
export const dynamic = 'force-dynamic';
export async function GET(req) {
  const admin = isAdmin(req);
  // loadData strips pitches/comments/verdict notes unless admin (Bryan).
  const data = await loadData(admin);
  return NextResponse.json({ ...data, admin });
}
