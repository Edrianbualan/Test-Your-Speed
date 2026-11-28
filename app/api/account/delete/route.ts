import { NextResponse } from 'next/server';
import { createClient } from '@supabase/supabase-js';

export async function POST(request: Request) {
  const serviceKey = process.env.SUPABASE_SERVICE_ROLE_KEY;
  const url = process.env.NEXT_PUBLIC_SUPABASE_URL;
  const token = request.headers.get('authorization')?.replace(/^Bearer\s+/i, '');
  if (!serviceKey || !url) return NextResponse.json({ error: 'Account deletion is not configured.' }, { status: 503 });
  if (!token) return NextResponse.json({ error: 'Sign in is required.' }, { status: 401 });
  const admin = createClient(url, serviceKey, { auth: { persistSession: false, autoRefreshToken: false } });
  const { data, error } = await admin.auth.getUser(token);
  if (error || !data.user) return NextResponse.json({ error: 'Session is invalid or expired.' }, { status: 401 });
  const deleted = await admin.auth.admin.deleteUser(data.user.id);
  if (deleted.error) return NextResponse.json({ error: deleted.error.message }, { status: 400 });
  return NextResponse.json({ success: true });
}
