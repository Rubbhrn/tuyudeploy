import 'package:flutter/foundation.dart';

import '../home/home_controller.dart';
import 'pet_name_model.dart';

/// Valida el nombre y delega su persistencia al controlador principal.
class PetNameController extends ChangeNotifier {
  PetNameController(this._homeController)
    : model = PetNameModel(_homeController.game.mascotName);

  final HomeController _homeController;
  final PetNameModel model;

  String get name => model.name;
  String? get error => model.error;

  void changeName(String value) {
    model.name = value;
    model.error = null;
    notifyListeners();
  }

  bool save() {
    final name = model.name.trim();
    model.error = PetNameModel.validateName(name);
    if (model.error == null && _homeController.renameMascot(name)) {
      notifyListeners();
      return true;
    }
    model.error ??= 'No se pudo guardar el nombre de tu mascota.';
    notifyListeners();
    return false;
  }
}
