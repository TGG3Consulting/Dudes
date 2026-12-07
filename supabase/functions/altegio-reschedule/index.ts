import { altegioAppointment, bookingInput, checkChangeWindow, confirmedBookingAttempt, ownedBooking, positiveId, serviceFor } from '../_shared/booking.ts';
import { authenticate, json, readBody, RequestError, serve } from '../_shared/request.ts';

serve(async (request) => {
  const body = await readBody(request);
  const auth = await authenticate(request);
  const owned = await ownedBooking(auth, body);
  const { booking, location, recordId } = owned;
  await checkChangeWindow(auth, booking.status, booking.datetime);
  if (!location.is_active) throw new RequestError(409, { error: 'location_inactive' });
  if (!await confirmedBookingAttempt(auth, owned)) {
    throw new RequestError(409, { error: 'booking_ownership_unverified' });
  }

  const input = bookingInput(body);
  const path = `locations/${location.companyId}/appointments/${recordId}`;
  const { data: current } = await altegioAppointment(path);
  const clientId = positiveId(current?.client?.id);
  const staffId = input.staffId || positiveId(current?.staff_id) || positiveId(current?.staff?.id);
  if (!clientId || !staffId || current?.deleted || current?.activity_id) {
    throw new RequestError(409, { error: 'reschedule_unavailable' });
  }

  const service = await serviceFor(location.companyId, input.serviceId, staffId);
  const existingService = Array.isArray(current.services)
    ? current.services.find((item: { id?: number }) => item.id === input.serviceId)
    : undefined;
  const length = service.durationMinutes
    ? service.durationMinutes * 60
    : existingService ? positiveId(current.seance_length ?? current.length) : undefined;
  if (!length) throw new RequestError(409, { error: 'service_duration_unavailable' });

  const { data: moved } = await altegioAppointment(path, {
    method: 'PUT',
    body: {
      staff_id: staffId,
      team_member_id: staffId,
      client: { id: clientId },
      services: [{
        id: input.serviceId,
        first_cost: existingService?.first_cost ?? service.price,
        discount: existingService?.discount ?? 0,
        cost: existingService?.cost ?? service.price,
      }],
      datetime: input.datetime,
      seance_length: length,
      save_if_busy: false,
      comment: input.comment ?? current.comment,
      attendance: current.attendance,
      resource_instance_ids: current.resource_instance_ids,
      sms_remain_hours: current.sms_remain_hours ?? current.notify_by_sms,
      email_remain_hours: current.email_remain_hours ?? current.notify_by_email,
    },
  });
  if (positiveId(moved?.id) !== recordId) {
    throw new RequestError(502, { error: 'reschedule_unconfirmed' });
  }
  const fields = {
    datetime: input.date.toISOString(),
    service_name: service.name,
    staff_name: moved?.staff?.name ?? moved?.team_member?.name ??
      (staffId === positiveId(current.staff_id ?? current.staff?.id) ? current.staff?.name : null) ??
      '—',
    duration_minutes: Math.ceil(length / 60),
    price: Number(moved?.services?.[0]?.cost ?? existingService?.cost ?? service.price),
  };
  const { error } = await auth.admin.from('bookings').update(fields).eq('id', booking.id);
  if (error) console.error('Reschedule update requires reconciliation:', booking.id, error.code);
  return json({ success: true, ...fields, sync_pending: Boolean(error) });
});
