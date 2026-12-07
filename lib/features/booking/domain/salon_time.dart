// The booking calendar is in Armenia. Store instants in UTC and display UTC+04.
const _salonOffset = Duration(hours: 4);

DateTime? parseSalonDateTime(String? value) {
  if (value == null || value.isEmpty) return null;
  final hasOffset = RegExp(r'(?:[zZ]|[+-]\d{2}:?\d{2})$').hasMatch(value);
  return DateTime.tryParse(hasOffset ? value : '$value+04:00')?.toUtc();
}

DateTime salonWallTime(DateTime instant) => instant.toUtc().add(_salonOffset);

DateTime salonMonthStart(DateTime instant) {
  final local = salonWallTime(instant);
  return DateTime.utc(local.year, local.month).subtract(_salonOffset);
}
