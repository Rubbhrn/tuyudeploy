import 'pet.dart';
import 'school_stage.dart';

/// Perfil creado al completar el registro.
class User {
  const User({
    required this.name,
    required this.pet,
    required this.schoolStage,
    required this.teacherEmail,
    this.petName,
  });

  final String name;
  final Pet pet;
  final SchoolStage schoolStage;
  final String teacherEmail;
  final String? petName;

  String get mascotName =>
      petName?.trim().isNotEmpty == true ? petName!.trim() : pet.name;
}
