import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';

const cors = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
  'Access-Control-Allow-Methods': 'GET, POST, OPTIONS',
};

export class RequestError extends Error {
  constructor(public status: number, public payload: Record<string, unknown>) {
    super(String(payload.error ?? 'request_failed'));
  }
}

export function json(payload: unknown, status = 200) {
  return new Response(JSON.stringify(payload), {
    status,
    headers: { ...cors, 'Content-Type': 'application/json' },
  });
}

export function serve(handler: (request: Request) => Promise<Response>) {
  Deno.serve(async (request) => {
    if (request.method === 'OPTIONS') return new Response(null, { status: 204, headers: cors });
    try {
      return await handler(request);
    } catch (error) {
      if (error instanceof RequestError) return json(error.payload, error.status);
      console.error('Request failed:', error instanceof Error ? error.name : 'unknown');
      return json({ error: 'request_failed' }, 500);
    }
  });
}

export async function authenticate(request: Request) {
  const authorization = request.headers.get('Authorization');
  if (!authorization) throw new RequestError(401, { error: 'unauthorized' });
  const url = Deno.env.get('SUPABASE_URL')!;
  const publicKey = Deno.env.get('SUPABASE_ANON_KEY')!;
  const client = createClient(url, publicKey, {
    global: { headers: { Authorization: authorization } },
    auth: { persistSession: false, autoRefreshToken: false },
  });
  const { data: { user }, error } = await client.auth.getUser();
  if (error || !user) throw new RequestError(401, { error: 'unauthorized' });
  const admin = createClient(url, Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!, {
    auth: { persistSession: false, autoRefreshToken: false },
  });
  return { user, client, admin, url, publicKey };
}

export async function readBody(request: Request): Promise<Record<string, unknown>> {
  if (request.method !== 'POST') throw new RequestError(405, { error: 'method_not_allowed' });
  try {
    const parsed = await request.json();
    if (parsed && typeof parsed === 'object' && !Array.isArray(parsed)) return parsed;
  } catch {
    // Respond consistently for invalid JSON and invalid body types.
  }
  throw new RequestError(400, { error: 'invalid_body' });
}
