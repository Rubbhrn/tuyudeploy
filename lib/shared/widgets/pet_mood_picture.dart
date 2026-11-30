import 'package:flutter/material.dart';

import '../../core/models/pet.dart';

/// Renders the selected mascot using the asset that matches its current mood.
class PetMoodPicture extends StatelessWidget {
  const PetMoodPicture({
    super.key,
    required this.pet,
    required this.mood,
    this.size = 100,
    this.fit = BoxFit.contain,
  });

  final Pet pet;
  final String mood;
  final double size;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final asset = switch (mood.toLowerCase()) {
      'sad' || 'triste' => pet.sadImageAsset,
      'happy' || 'feliz' => pet.happyImageAsset,
      _ => pet.normalImageAsset,
    };

    if (asset == null) {
      return SizedBox(
        width: size,
        height: size,
        child: Center(
          child: Text(pet.emoji, style: TextStyle(fontSize: size * .72)),
        ),
      );
    }

    return Image.asset(
      asset,
      width: size,
      height: size,
      fit: fit,
      semanticLabel: '${pet.name}, estado $mood',
      errorBuilder: (context, error, stackTrace) => SizedBox(
        width: size,
        height: size,
        child: Center(
          child: Text(pet.emoji, style: TextStyle(fontSize: size * .72)),
        ),
      ),
    );
  }
}
