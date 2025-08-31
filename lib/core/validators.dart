String? emailValidator(String? v) {
  if (v == null || v.isEmpty) return 'Email required';
  final ok = RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(v);
  return ok ? null : 'Invalid email';
}


String? passwordValidator(String? v) {
  if (v == null || v.isEmpty) return 'Password required';
  if (v.length < 6) return 'Min 6 characters';
  return null;
}


String? notEmpty(String? v, [String label = 'This field']) {
  if (v == null || v.trim().isEmpty) return '$label is required';
  return null;
}


