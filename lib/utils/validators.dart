String? validateNameInput(String? value) {
  if (value == null || value.trim().isEmpty) {
    return 'Nama tidak boleh kosong';
  }
  return null;
}

String? validateEmailInput(String? value) {
  final email = value?.trim() ?? '';
  if (email.isEmpty) return 'Email tidak boleh kosong';
  final valid = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);
  if (!valid) return 'Format email tidak valid';
  return null;
}

String? validatePasswordInput(String? value) {
  if (value == null || value.isEmpty) return 'Kata sandi tidak boleh kosong';
  if (value.length < 6) return 'Kata sandi minimal 6 karakter';
  return null;
}

String? validateConfirmPassword(String? value, String password) {
  if (value == null || value.isEmpty) {
    return 'Konfirmasi kata sandi tidak boleh kosong';
  }
  if (value != password) return 'Konfirmasi kata sandi tidak sama';
  return null;
}

String? validateHabitName(String? value) {
  final name = value?.trim() ?? '';
  if (name.isEmpty) return 'Nama kebiasaan tidak boleh kosong';
  if (name.length > 40) return 'Maksimal 40 karakter';
  return null;
}