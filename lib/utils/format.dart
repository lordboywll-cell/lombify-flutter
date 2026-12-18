const List<String> _bulan = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
  'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
];

/// DateTime(2026, 12, 18) -> '18 Des 2026'
String formatTanggal(DateTime tanggal) =>
    '${tanggal.day} ${_bulan[tanggal.month - 1]} ${tanggal.year}';
