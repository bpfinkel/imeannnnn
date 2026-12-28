import { NextResponse } from 'next/server';
import { loadData } from '../../../lib/supabase';
import { isAdmin } from '../../../lib/admin';
export const dynamic = 'force-dynamic';
export async function GET(req) {
  const data = await loadData();
  return NextResponse.json({ ...data, admin: isAdmin(req) });
}
