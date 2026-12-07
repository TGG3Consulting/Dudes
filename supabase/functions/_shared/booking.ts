import { authenticate, RequestError } from './request.ts';

type Auth = Awaited<ReturnType<typeof authenticate>>;
export type Body = Record<string, unknown>;

export function positiveId(value: unknown): number | undefined {
  if (typeof value !== 'number' && !(typeof value === 'string' && /^\d+$/.test(value))) return;
  const id = Number(value);
  if (Number.isSafeInteger(id) && id > 0) return id;
}

export function bookingInput(body: Body) {
  const serviceIds = Array.isArray(body.service_ids) ? body.service_ids.map(positiveId) : [];
  const supplied = body.datetime;
  const isZonedTime = typeof supplied === 'string' &&
    /^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}(?::\d{2}(?:\.\d{1,6})?)?(?:Z|[+-]\d{2}:?\d{2})$/.test(supplied);
  const date = isZonedTime ? new Date(supplied) : null;
  if (serviceIds.length !== 1 || serviceIds[0] == null ||
      !date || !Number.isFinite(date.getTime()) || date.getTime() <= Date.now()) {
    throw new RequestError(400, { error: 'invalid_booking' });
  }
  // Altegio accepts a date with the location's UTC offset.
  const datetime = new Date(date.getTime() + 4 * 60 * 60 * 1000)
    .toISOString().replace(/\.\d{3}Z$/, '+04:00');
  return {
    date, datetime,
    serviceId: serviceIds[0],
    staffId: positiveId(body.staff_id) ?? 0,
    comment: typeof body.comment === 'string' ? body.comment.trim().slice(0, 500) : undefined,
  };
}

export async function locationFor(auth: Auth, id: unknown) {
  if (typeof id !== 'string') throw new RequestError(400, { error: 'location_required' });
  const { data, error } = await auth.client.from('locations')
    .select('id, name, address, is_active, altegio_branch_id, altegio_storage_id').eq('id', id).maybeSingle();
  if (error) throw error;
  const companyId = positiveId(data?.altegio_branch_id);
  if (!data || !companyId) throw new RequestError(404, { error: 'location_not_found' });
  return { ...data, companyId };
}

export async function bookingLocation(auth: Auth, body: Body) {
  if (typeof body.location_id === 'string') return await locationFor(auth, body.location_id);
  const companyId = positiveId(body.company_id);
  if (!companyId) throw new RequestError(400, { error: 'location_required' });
  const { data, error } = await auth.client.from('locations')
    .select('id, name, address, is_active, altegio_branch_id')
    .eq('is_active', true).eq('altegio_branch_id', companyId).maybeSingle();
  if (error) throw error;
  if (!data) throw new RequestError(404, { error: 'location_not_found' });
  return { ...data, companyId };
}

export async function bookingQuery(request: Request) {
  const auth = await authenticate(request);
  const query = new URL(request.url).searchParams;
  const location = await bookingLocation(auth, { company_id: query.get('company_id') });
  return { companyId: location.companyId, query };
}

export async function ownedBooking(auth: Auth, body: Body) {
  const recordId = positiveId(body.record_id);
  if (!recordId) throw new RequestError(400, { error: 'invalid_record_id' });
  let query = auth.admin.from('bookings')
    .select('id, location_id, status, datetime, record_hash')
    .eq('user_id', auth.user.id).eq('altegio_record_id', recordId);
  if (typeof body.location_id === 'string') query = query.eq('location_id', body.location_id);
  const { data: booking, error } = await query.maybeSingle();
  if (error) throw error;
  if (!booking) throw new RequestError(404, { error: 'booking_not_found' });
  const location = await locationFor(auth, booking.location_id);
  return { booking, location, recordId };
}

export async function confirmedBookingAttempt(
  auth: Auth,
  { booking, recordId }: Awaited<ReturnType<typeof ownedBooking>>,
) {
  const { data, error } = await auth.admin.from('dudes_booking_attempts')
    .select('id, record_hash').eq('id', booking.id).eq('user_id', auth.user.id)
    .eq('location_id', booking.location_id).eq('external_record_id', recordId)
    .eq('state', 'confirmed').maybeSingle();
  if (error) throw error;
  return data;
}

export async function checkChangeWindow(auth: Auth, status: string, datetime: string) {
  const { data, error } = await auth.admin.from('app_settings')
    .select('cancel_before_minutes').eq('is_current', true).maybeSingle();
  if (error) throw error;
  if (status !== 'confirmed' ||
      !(Date.parse(datetime) > Date.now() + (data?.cancel_before_minutes ?? 120) * 60_000)) {
    throw new RequestError(409, { error: 'booking_locked' });
  }
}

export async function altegio(
  path: string,
  { method = 'GET', body, useBusinessUser = true, userToken }:
    { method?: string; body?: unknown; useBusinessUser?: boolean; userToken?: string } = {},
) {
  const partner = Deno.env.get('ALTEGIO_PARTNER_TOKEN');
  const user = userToken ?? Deno.env.get('ALTEGIO_USER_TOKEN');
  if (!partner || (useBusinessUser && !user)) throw new RequestError(503, { error: 'altegio_unavailable' });
  const response = await fetch(`https://api.alteg.io/api/v1/${path}`, {
    method,
    headers: {
      Authorization: useBusinessUser ? `Bearer ${partner}, User ${user}` : `Bearer ${partner}`,
      Accept: 'application/vnd.api.v2+json',
      'Content-Type': 'application/json',
    },
    body: body === undefined ? undefined : JSON.stringify(body),
    signal: AbortSignal.timeout(15000),
  });
  const result = response.status === 204 ? { success: true } : await response.json().catch(() => null);
  if (!response.ok || result?.success === false) {
    throw new RequestError(response.status >= 400 && response.status < 500 ? response.status : 502,
      { error: 'altegio_rejected', meta: result?.meta, errors: result?.errors });
  }
  if (result === null) throw new RequestError(502, { error: 'altegio_invalid_response' });
  return result;
}

export function isAltegioAccessError(error: unknown): error is RequestError {
  return error instanceof RequestError && (
    error.payload.error === 'altegio_unavailable' ||
    (error.payload.error === 'altegio_rejected' && (error.status === 401 || error.status === 403))
  );
}

export async function altegioAppointment(
  path: string,
  options?: { method?: string; body?: unknown },
) {
  try {
    return await altegio(path, {
      ...options,
      userToken: Deno.env.get('ALTEGIO_BOOKING_USER_TOKEN'),
    });
  } catch (error) {
    if (!isAltegioAccessError(error)) throw error;
    console.warn('Altegio denied appointment access', {
      method: options?.method ?? 'GET',
      location: path.match(/^locations\/(\d+)/)?.[1],
      upstreamStatus: error.status,
    });
    throw new RequestError(503, { error: 'booking_provider_access_denied' });
  }
}

export async function serviceFor(companyId: number, serviceId: number, staffId: number) {
  const query = staffId > 0 ? `?without_seances=1&staff_id=${staffId}` : '?without_seances=1';
  const result = await altegio(`book_services/${companyId}${query}`, { useBusinessUser: false });
  const services = result?.data?.services ?? result?.services ?? result?.data;
  const service = Array.isArray(services) ? services.find((item) => positiveId(item?.id) === serviceId) : null;
  const name = typeof service?.title === 'string' ? service.title : service?.name;
  const price = Number(service?.price_min ?? service?.price);
  const durationSeconds = positiveId(service?.seance_length ?? service?.session_length);
  const durationMinutes = durationSeconds ? Math.ceil(durationSeconds / 60) : positiveId(service?.duration);
  if (!name || !Number.isFinite(price) || price < 0) {
    throw new RequestError(409, { error: 'service_unavailable' });
  }
  return { name, price, durationMinutes };
}

export function normalizedPhone(value: unknown) {
  if (typeof value !== 'string') return;
  const match = value.trim().replace(/[\s()-]/g, '').match(/^(?:\+?374|0)?([0-9]{8})$/);
  if (match) return `+374${match[1]}`;
}

export async function sellingStorage(companyId: number, configured: unknown) {
  const { data } = await altegio(`storages/${companyId}`);
  const expected = positiveId(configured);
  const selling = Array.isArray(data) ? data.filter((storage) => Number(storage.for_sale) === 1) : [];
  const chosen = expected ? selling.find((entry) => positiveId(entry.id) === expected)
    : selling.length === 1 ? selling[0] : null;
  const id = positiveId(chosen?.id);
  if (!id) throw new RequestError(422, { error: 'sale_storage_required' });
  return id;
}
