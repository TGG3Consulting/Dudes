import { assertEquals } from 'jsr:@std/assert@1';

type Handler = (request: Request) => Promise<Response>;
const serve = Deno.serve;
const fetch = globalThis.fetch;
let handler: Handler | undefined;
Object.defineProperty(Deno, 'serve', {
  configurable: true,
  value: (candidate: Handler) => { handler = candidate; return {}; },
});
try {
  await import('../supabase/functions/altegio-cancel/index.ts');
} finally {
  Object.defineProperty(Deno, 'serve', { configurable: true, value: serve });
}

function json(data: unknown, status = 200) {
  return new Response(JSON.stringify(data), {
    status,
    headers: { 'content-type': 'application/json' },
  });
}

const owner = '00000000-0000-4000-8000-000000000001';
const hash = 'synthetic-booking-hash';
const attemptHash = 'verified-attempt-hash';

async function exercise({ verified = true, permitted = true, upstreamStatus = 200, onlineStatus = 200, storedProof = attemptHash } = {}) {
  Deno.env.set('SUPABASE_URL', 'https://dudes-cancel-fixture.test');
  Deno.env.set('SUPABASE_ANON_KEY', 'fixture-public');
  Deno.env.set('SUPABASE_SERVICE_ROLE_KEY', 'fixture-service');
  Deno.env.set('ALTEGIO_PARTNER_TOKEN', 'fixture-partner');
  Deno.env.set('ALTEGIO_USER_TOKEN', 'fixture-user');
  Deno.env.set('ALTEGIO_BOOKING_USER_TOKEN', 'fixture-booking-user');
  let state = 'confirmed';
  const calls: string[] = [];
  globalThis.fetch = async (input, options) => {
    const request = new Request(input, options);
    const url = new URL(request.url);
    switch (url.pathname) {
      case '/auth/v1/user': return json({ id: owner });
      case '/rest/v1/bookings':
        if (request.method === 'PATCH') {
          assertEquals(url.searchParams.get('id'), 'eq.booking');
          assertEquals(await request.json(), { status: 'cancelled', visit_status: 'cancelled' });
          state = 'cancelled';
          return new Response(null, { status: 204 });
        }
        assertEquals(url.searchParams.get('user_id'), `eq.${owner}`);
        return json(permitted ? [{
          id: 'booking', location_id: 'komitas', datetime: '2099-03-20T08:00:00Z',
          status: state, record_hash: hash,
        }] : []);
      case '/rest/v1/locations':
        return json([{ id: 'komitas', altegio_branch_id: 1414852 }]);
      case '/rest/v1/app_settings': return json([{ cancel_before_minutes: 120 }]);
      case '/rest/v1/dudes_booking_attempts':
        return json(verified ? [{ id: 'booking', record_hash: storedProof }] : []);
      default:
        if (url.hostname === 'api.alteg.io') {
          assertEquals(request.method, 'DELETE');
          calls.push(`${url.pathname} ${request.headers.get('authorization')}`);
          const status = url.pathname.includes('/user/records/') ? onlineStatus : upstreamStatus;
          return json({ success: status === 200 }, status);
        }
        throw new Error(`Unexpected fixture route ${url.pathname}`);
    }
  };
  const invoke = () => handler!(new Request('https://dudes-cancel-fixture.test/functions/v1/altegio-cancel', {
    method: 'POST',
    headers: { authorization: 'Bearer fixture-jwt', 'content-type': 'application/json' },
    body: JSON.stringify({ record_id: 72, company_id: 40432, record_hash: 'not-the-server-hash' }),
  }));
  try {
    const response = await invoke();
    if (response.ok) assertEquals((await invoke()).status, 200);
    return { status: response.status, state, calls };
  } finally {
    globalThis.fetch = fetch;
  }
}

Deno.test('Verified cancellation uses the stored location and survives a retry', async () => {
  assertEquals(await exercise(), {
    status: 200, state: 'cancelled',
    calls: ['/api/v1/locations/1414852/appointments/72 Bearer fixture-partner, User fixture-booking-user'],
  });
});

Deno.test('Legacy cancellation uses vendor hash validation without business permissions', async () => {
  assertEquals(await exercise({ verified: false }), {
    status: 200, state: 'cancelled',
    calls: [`/api/v1/user/records/72/${hash} Bearer fixture-partner`],
  });
});

Deno.test('Cancellation rejects other bookings and preserves state when Altegio rejects the request', async () => {
  assertEquals(await exercise({ permitted: false }), { status: 404, state: 'confirmed', calls: [] });
  const rejected = await exercise({ upstreamStatus: 503 });
  assertEquals(rejected.status, 502);
  assertEquals(rejected.state, 'confirmed');
  assertEquals(rejected.calls.length, 1);
});

Deno.test('A business access refusal uses only the proof from the confirmed server attempt', async () => {
  for (const upstreamStatus of [401, 403]) {
    assertEquals(await exercise({ upstreamStatus }), {
      status: 200, state: 'cancelled', calls: [
        '/api/v1/locations/1414852/appointments/72 Bearer fixture-partner, User fixture-booking-user',
        `/api/v1/user/records/72/${attemptHash} Bearer fixture-partner`,
      ],
    });
  }
});

Deno.test('Cancellation preserves the booking when the server proof is missing or the online API refuses it', async () => {
  const withoutProof = await exercise({ upstreamStatus: 403, storedProof: '' });
  assertEquals([withoutProof.status, withoutProof.state, withoutProof.calls.length], [503, 'confirmed', 1]);
  const denied = await exercise({ upstreamStatus: 403, onlineStatus: 403 });
  assertEquals([denied.status, denied.state, denied.calls.length], [503, 'confirmed', 2]);
});
