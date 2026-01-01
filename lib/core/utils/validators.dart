class Validators {
  static String? email(String? v) {
    final value = (v ?? '').trim();
    if (value.isEmpty) return 'Email is required';
    final ok = RegExp(r'^[\w\.-]+@([\w-]+\.)+[\w-]{2,}$').hasMatch(value);
    if (!ok) return 'Enter a valid email';
    return null;
  }

  static String? password(String? v) {
    final value = (v ?? '').trim();
    if (value.isEmpty) return 'Password is required';
    if (value.length < 6) return 'Password must be at least 6 characters';
    return null;
  }

  static String? requiredText(String? v, {String fieldName = 'Field'}) {
    final value = (v ?? '').trim();
    if (value.isEmpty) return '$fieldName is required';
    return null;
  }

  static String? taskTitle(String? v) {
    final value = (v ?? '').trim();
    if (value.isEmpty) return 'Task title is required';
    if (value.length < 3) return 'Title must be at least 3 characters';
    if (value.length > 80) return 'Title too long (max 80)';
    return null;
  }
}
