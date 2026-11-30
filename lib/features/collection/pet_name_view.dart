import 'package:flutter/material.dart';

import '../home/home_controller.dart';
import 'pet_name_controller.dart';

/// Diálogo de presentación para cambiar el nombre del compañero animal.
class PetNameView extends StatefulWidget {
  const PetNameView({super.key, required this.homeController});

  final HomeController homeController;

  @override
  State<PetNameView> createState() => _PetNameViewState();
}

class _PetNameViewState extends State<PetNameView> {
  late final PetNameController controller;
  late final TextEditingController input;

  @override
  void initState() {
    super.initState();
    controller = PetNameController(widget.homeController);
    input = TextEditingController(text: controller.name);
  }

  @override
  void dispose() {
    input.dispose();
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: controller,
    builder: (context, _) => AlertDialog(
      backgroundColor: const Color(0xFF211957),
      title: const Text(
        'Ponle un nombre',
        style: TextStyle(color: Colors.white),
      ),
      content: TextField(
        autofocus: true,
        controller: input,
        maxLength: 18,
        textCapitalization: TextCapitalization.words,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: 'Nombre de tu mascota',
          errorText: controller.error,
          hintStyle: const TextStyle(color: Colors.white54),
          enabledBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.white38),
          ),
          focusedBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: Color(0xFFFFD54F)),
          ),
        ),
        onChanged: controller.changeName,
        onSubmitted: (_) => _save(context),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () => _save(context),
          child: const Text('Guardar'),
        ),
      ],
    ),
  );

  void _save(BuildContext context) {
    if (controller.save()) Navigator.pop(context, true);
  }
}
