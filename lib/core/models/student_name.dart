class StudentName {
  static const maxLength = 40;

  static String? validationError(String value) {
    final name = value.trim();
    if (name.isEmpty) return 'El nombre del alumno es obligatorio.';
    if (name.length > maxLength) {
      return 'El nombre no puede superar $maxLength caracteres.';
    }
    return null;
  }
}
