/// Estado de edición del nombre de la mascota.
class PetNameModel {
  PetNameModel(String initialName) : name = initialName;

  String name;
  String? error;

  static String? validateName(String value) {
    final name = value.trim();
    if (name.isEmpty) return 'Escribe un nombre para tu mascota.';
    if (name.length > 18) return 'El nombre puede tener hasta 18 caracteres.';
    return null;
  }
}
