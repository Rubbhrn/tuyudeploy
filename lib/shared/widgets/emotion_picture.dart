import 'package:flutter/material.dart';

import '../../core/models/emotion.dart';

class EmotionPicture extends StatelessWidget {
  const EmotionPicture({
    super.key,
    required this.emotion,
    this.size = 48,
    this.fit = BoxFit.contain,
  });

  final Emotion emotion;
  final double size;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) => Image(
    image: ExactAssetImage(emotion.imageAsset),
    width: size,
    height: size,
    fit: fit,
    semanticLabel: emotion.name,
    errorBuilder: (context, error, stackTrace) => SizedBox(
      width: size,
      height: size,
      child: Center(
        child: Text(emotion.emoji, style: TextStyle(fontSize: size * .7)),
      ),
    ),
  );
}
