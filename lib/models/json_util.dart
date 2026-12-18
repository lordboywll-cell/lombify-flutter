/// Pembantu baca JSON dari Laravel. Angka kadang terkirim sebagai teks,
/// jadi dua-duanya diterima.
int bacaInt(Object? value, {int kosong = 0}) {
  if (value is int) return value;
  if (value is String) return int.tryParse(value) ?? kosong;
  return kosong;
}

int? bacaIntOpsional(Object? value) {
  if (value is int) return value;
  if (value is String) return int.tryParse(value);
  return null;
}

String bacaTeks(Object? value) => value is String ? value : '';

/// created_at Laravel ("2026-12-15T03:00:00.000000Z") jadi waktu lokal.
DateTime bacaTanggal(Object? value) {
  if (value is String) {
    final hasil = DateTime.tryParse(value);
    if (hasil != null) return hasil.toLocal();
  }
  return DateTime.now();
}
