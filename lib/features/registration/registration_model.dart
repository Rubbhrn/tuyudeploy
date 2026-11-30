import '../../core/models/pet.dart';
import '../../core/models/school_stage.dart';
import '../../core/models/user.dart';

/// Datos editables y resultado del formulario de registro.
class RegistrationModel {
  String name = '';
  String teacherCode = '';
  String petName = '';
  Pet? selectedPet;
  SchoolStage? selectedSchoolStage;
  User? registeredUser;
  String? errorMessage;
}
