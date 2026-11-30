import 'package:flutter/foundation.dart';

import '../../core/models/pet.dart';
import '../../core/models/school_stage.dart';
import '../../core/models/user.dart';
import 'registration_model.dart';

/// Processes registration form values without interpreting the teacher code.
/// The code is sent only to the server-side redemption Edge Function.
class RegistrationController extends ChangeNotifier {
  RegistrationController({RegistrationModel? model})
    : model = model ?? RegistrationModel();

  final RegistrationModel model;

  String? get errorMessage => model.errorMessage;
  String get name => model.name;
  String get teacherCode => model.teacherCode;
  String get petName => model.petName;
  User? get registeredUser => model.registeredUser;

  String? get mensajeError => errorMessage;
  Pet? get companeroSeleccionado => selectedPet;
  SchoolStage? get etapaSeleccionada => selectedSchoolStage;
  Pet? get selectedPet => model.selectedPet;
  SchoolStage? get selectedSchoolStage => model.selectedSchoolStage;

  void updateName(String value) {
    model.name = value;
    _clearPreviousResult();
  }

  void actualizarNombre(String value) => updateName(value);

  void selectPet(Pet pet) {
    final previousPetName = model.selectedPet?.name;
    model.selectedPet = pet;
    if (model.petName.trim().isEmpty || model.petName == previousPetName) {
      model.petName = pet.name;
    }
    _clearPreviousResult();
  }

  void updatePetName(String value) {
    model.petName = value;
    _clearPreviousResult();
  }

  void seleccionarCompanero(Pet pet) => selectPet(pet);

  void selectSchoolStage(SchoolStage stage) {
    model.selectedSchoolStage = stage;
    _clearPreviousResult();
  }

  void seleccionarEtapa(SchoolStage stage) => selectSchoolStage(stage);

  void updateTeacherCode(String value) {
    model.teacherCode = value;
    _clearPreviousResult();
  }

  void actualizarCodigoProfesor(String value) => updateTeacherCode(value);

  User? confirmRegistration() {
    if (model.name.trim().isEmpty ||
        model.selectedPet == null ||
        model.selectedSchoolStage == null ||
        model.teacherCode.trim().isEmpty) {
      model.errorMessage = 'Completa todos los campos para continuar.';
      model.registeredUser = null;
      notifyListeners();
      return null;
    }

    model.registeredUser = User(
      name: model.name.trim(),
      pet: model.selectedPet!,
      petName: model.petName.trim().isEmpty
          ? model.selectedPet!.name
          : model.petName.trim(),
      schoolStage: model.selectedSchoolStage!,
      // The server resolves the teacher. Do not decode or retain the code.
      teacherEmail: '',
    );
    model.errorMessage = null;
    notifyListeners();
    return model.registeredUser;
  }

  User? confirmar() => confirmRegistration();

  void _clearPreviousResult() {
    model.errorMessage = null;
    model.registeredUser = null;
    notifyListeners();
  }
}
