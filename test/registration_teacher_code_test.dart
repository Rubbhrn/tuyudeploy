import 'package:flutter_test/flutter_test.dart';
import 'package:tuyu/core/models/pet.dart';
import 'package:tuyu/core/models/school_stage.dart';
import 'package:tuyu/features/registration/registration_controller.dart';

void main() {
  late RegistrationController controller;

  setUp(() {
    controller = RegistrationController();
    controller.updateName('Alex');
    controller.selectPet(availablePets.first);
    controller.selectSchoolStage(availableSchoolStages.first);
  });

  test('does not decode or retain the teacher code in the local profile', () {
    controller.updateTeacherCode('6162');

    final user = controller.confirmRegistration();
    expect(user, isNotNull);
    expect(user!.teacherEmail, isEmpty);
    expect(controller.teacherCode, '6162');
  });

  test('leaves code format validation to the Edge Function', () {
    controller.updateTeacherCode('not-hex-or-a-local-email');

    expect(controller.confirmRegistration(), isNotNull);
    expect(controller.errorMessage, isNull);
  });

  test('rejects an incomplete registration', () {
    controller.updateTeacherCode('');

    expect(controller.confirmRegistration(), isNull);
    expect(controller.errorMessage, isNotNull);
  });
}
