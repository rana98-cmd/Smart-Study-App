/// Form validators shared by all add/edit screens.
class Validators {
  Validators._();

  static String? required(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) return '$fieldName is required';
    return null;
  }

  static String? maxLength(String? value, String fieldName, int max) {
    final error = required(value, fieldName);
    if (error != null) return error;
    if (value!.trim().length > max) return '$fieldName is too long (max $max characters)';
    return null;
  }
}
