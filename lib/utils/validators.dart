/// Fungsi validasi dipakai oleh TextFormField.validator.
String? validateRequired(String? value, String label) {
  if (value == null || value.trim().isEmpty) {
    return '$label wajib diisi.';
  }
  return null;
}

String? validateEmail(String? value) {
  final email = value?.trim() ?? '';
  if (email.isEmpty) return 'Email wajib diisi.';
  final pattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  return pattern.hasMatch(email) ? null : 'Format email tidak valid.';
}

String? validatePassword(String? value) {
  if (value == null || value.isEmpty) return 'Password wajib diisi.';
  return null;
}

/// NIM wajib diisi dan cuma boleh angka.
String? validateNim(String? value) {
  final nim = value?.trim() ?? '';
  if (nim.isEmpty) return 'NIM wajib diisi.';
  return RegExp(r'^\d+$').hasMatch(nim) ? null : 'NIM hanya boleh angka.';
}
