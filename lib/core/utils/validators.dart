class Validators {
  static String? required(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return '$label wajib diisi';
    }
    return null;
  }

  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final cleaned = value.replaceAll(RegExp(r'[\s+-]'), '');
    if (!RegExp(r'^[0-9]{8,15}$').hasMatch(cleaned)) {
      return 'Nomor HP tidak valid';
    }
    return null;
  }

  static String? positive(num value, String label) {
    if (value <= 0) return '$label harus lebih dari 0';
    return null;
  }
}
