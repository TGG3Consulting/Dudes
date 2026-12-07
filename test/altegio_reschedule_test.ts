import { assertEquals } from 'jsr:@std/assert@1';

const fakeUser = '00000000-0000-4000-8000-000000000001';
const appointmentId = 704;
const oldDate = '2099-01-02T09:00:00.000Z';
const newDate = '2099-01-04T10:00:00.000Z';

type Handler = (request: Request) => Promise<Response>;

const realServe = Deno.serve;
const realFetch = globalThis.fetch;
let entrypoint: Handler | undefined;
Object.defineProperty(Deno, 'serve', {
  configurable: true,
  value: (handler: Handler) => {
    entrypoint = handler;
    return {};
  },
});
try {
  await import('../supabase/functions/altegio-reschedule/index.ts');
} finally {
  Object.defineProperty(Deno, 'serve', { configurable: true, value: realServe });
}

function response(data: unknown, status = 200) {
  return new Response(JSON.stringify(data), {
    status,
    headers: { 'Content-Type': 'application/json' },
  });
}

async function exercise(failUpdate: boolean, verified = true, deniedAt?: 'GET' | 'PUT') {
  Deno.env.set('SUPABASE_URL', 'https://dudes-fixture.test');
  Deno.env.set('SUPABASE_ANON_KEY', 'fixture-public');
  Deno.env.set('SUPABASE_SERVICE_ROLE_KEY', 'fixture-service');
  Deno.env.set('ALTEGIO_PARTNER_TOKEN', 'fixture-partner');
  Deno.env.set('ALTEGIO_USER_TOKEN', 'fixture-user');
  let stored = oldDate;
  let remote = oldDate;
  const writes: string[] = [];
  globalThis.fetch = async (input, init) => {
    const request = new Request(input, init);
    const url = new URL(request.url);
    if (url.hostname === 'dudes-fixture.test') {
      if (url.pathname === '/auth/v1/user') {
        return response({ id: fakeUser, email: 'test@dudes-fixture.test', user_metadata: {} });
      }
      if (url.pathname === '/rest/v1/locations') {
        return response({ id: 'komitas', altegio_branch_id: 1414852, is_active: true });
      }
      if (url.pathname === '/rest/v1/app_settings') return response({ cancel_before_minutes: 120 });
      if (url.pathname === '/rest/v1/dudes_booking_attempts') {
        assertEquals(url.searchParams.get('user_id'), `eq.${fakeUser}`);
        assertEquals(url.searchParams.get('location_id'), 'eq.komitas');
        assertEquals(url.searchParams.get('external_record_id'), `eq.${appointmentId}`);
        assertEquals(url.searchParams.get('state'), 'eq.confirmed');
        return response(verified ? [{ id: 'local-appointment' }] : []);
      }
      if (url.pathname === '/rest/v1/bookings') {
        if (request.method === 'PATCH') {
          const data = await request.json();
          stored = data.datetime;
          return new Response(null, { status: 204 });
        }
        assertEquals(url.searchParams.get('user_id'), `eq.${fakeUser}`);
        assertEquals(url.searchParams.get('location_id'), 'eq.komitas');
        return response({ id: 'local-appointment', location_id: 'komitas', datetime: stored, status: 'confirmed' });
      }
    }
    if (url.hostname === 'api.alteg.io') {
      if (url.pathname === '/api/v1/book_services/1414852') {
        return response({ success: true, data: { services: [{ id: 41, title: 'Haircut', price_min: 5000, session_length: 2700 }] } });
      }
      if (request.method !== 'GET') writes.push(`${request.method} ${url.pathname}`);
      if (url.pathname === `/api/v1/locations/1414852/appointments/${appointmentId}`) {
        if (request.method === deniedAt) return response({ success: false, meta: { message: 'Access denied' } }, 403);
        if (request.method === 'GET') {
          return response({ success: true, data: {
            id: appointmentId, datetime: remote, staff_id: 71, client: { id: 13 },
            services: [{ id: 41, cost: 5000 }], staff: { name: 'QA Barber' },
          } });
        }
        if (request.method === 'PUT') {
          const details = await request.json();
          assertEquals(details.datetime, '2099-01-04T14:00:00+04:00');
          assertEquals(details.save_if_busy, false);
          assertEquals(details.seance_length, 2700);
          if (failUpdate) return response({ success: false }, 503);
          remote = new Date(details.datetime).toISOString();
          return response({ success: true, data: { id: appointmentId, staff: { name: 'QA Barber' } } });
        }
      }
    }
    throw new Error(`Unexpected mock request: ${request.method} ${url.pathname}`);
  };
  try {
    const result = await entrypoint!(new Request('https://dudes-fixture.test/functions/v1/altegio-reschedule', {
      method: 'POST',
      headers: { Authorization: 'Bearer fixture-jwt', 'Content-Type': 'application/json' },
      body: JSON.stringify({
        record_id: appointmentId, location_id: 'komitas', company_id: 40432,
        service_ids: [41], staff_id: 71, datetime: newDate,
      }),
    }));
    if (!verified) {
      assertEquals(result.status, 409);
      assertEquals(writes, []);
      assertEquals(stored, oldDate);
      assertEquals(remote, oldDate);
      return;
    }
    if (deniedAt) {
      assertEquals(result.status, 503);
      assertEquals(await result.json(), { error: 'booking_provider_access_denied' });
      assertEquals(writes, deniedAt === 'GET' ? [] : [`PUT /api/v1/locations/1414852/appointments/${appointmentId}`]);
      assertEquals(stored, oldDate);
      assertEquals(remote, oldDate);
      return;
    }
    assertEquals(writes, [`PUT /api/v1/locations/1414852/appointments/${appointmentId}`]);
    if (failUpdate) {
      assertEquals(result.status, 502);
      assertEquals(stored, oldDate);
      assertEquals(remote, oldDate);
    } else {
      assertEquals(result.status, 200);
      assertEquals(stored, newDate);
      assertEquals(remote, newDate);
      assertEquals((await result.json()).sync_pending, false);
    }
  } finally {
    globalThis.fetch = realFetch;
  }
}

Deno.test('Altegio 503 leaves the original booking and time intact', () => exercise(true));
Deno.test('reschedule updates the original Komitas booking in place', () => exercise(false));
Deno.test('reschedule requires a verified server booking', () => exercise(false, false));
Deno.test('403 while reading an appointment never changes it', () => exercise(false, true, 'GET'));
Deno.test('403 during rescheduling preserves the original appointment and local time', () => exercise(false, true, 'PUT'));
