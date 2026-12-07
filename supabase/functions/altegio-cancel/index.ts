import { altegio, altegioAppointment, checkChangeWindow, confirmedBookingAttempt, isAltegioAccessError, ownedBooking } from '../_shared/booking.ts';
import { authenticate, json, readBody, RequestError, serve } from '../_shared/request.ts';

serve(async (request) => {
  const body = await readBody(request);
  const auth = await authenticate(request);
  const owned = await ownedBooking(auth, body);
  const { booking, location, recordId } = owned;
  if (booking.status === 'cancelled') return json({ success: true });
  await checkChangeWindow(auth, booking.status, booking.datetime);

  const attempt = await confirmedBookingAttempt(auth, owned);
  let b2bAccessError: RequestError | undefined;
  if (attempt) {
    try {
      await altegioAppointment(`locations/${location.companyId}/appointments/${recordId}`, { method: 'DELETE' });
    } catch (error) {
      if (!(error instanceof RequestError) || error.payload.error !== 'booking_provider_access_denied') throw error;
      b2bAccessError = error;
    }
  }
  if (!attempt || b2bAccessError) {
    // Altegio verifies this vendor-issued proof for this appointment independently.
    const hash = attempt ? attempt.record_hash : booking.record_hash;
    if (typeof hash !== 'string' || !/^[a-zA-Z0-9_-]{16,256}$/.test(hash)) {
      throw b2bAccessError ?? new RequestError(409, { error: 'booking_ownership_unverified' });
    }
    try {
      await altegio(`user/records/${recordId}/${hash}`, { method: 'DELETE', useBusinessUser: false });
    } catch (error) {
      if (!isAltegioAccessError(error)) throw error;
      console.warn('Altegio denied online cancellation', { location: location.companyId, upstreamStatus: error.status });
      throw new RequestError(503, { error: 'booking_provider_access_denied' });
    }
  }
  const { error } = await auth.admin.from('bookings')
    .update({ status: 'cancelled', visit_status: 'cancelled' }).eq('id', booking.id).eq('status', 'confirmed');
  if (error) console.error('Cancellation update requires reconciliation:', booking.id, error.code);
  return json({ success: true, sync_pending: Boolean(error) });
});
