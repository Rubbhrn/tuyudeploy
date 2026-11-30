import 'package:flutter/material.dart';

class Emotion {
  const Emotion({
    required this.name,
    required this.emoji,
    required this.imageAsset,
    required this.color,
    required this.description,
    required this.example,
    required this.tip,
  });

  final String name;
  final String emoji;
  final String imageAsset;
  final Color color;
  final String description;
  final String example;
  final String tip;
}

const emotions = <Emotion>[
  Emotion(
    name: 'Alegría',
    emoji: '😄',
    imageAsset: 'assets/images/emociones/png/alegria.png',
    color: Color(0xFFFFD54F),
    description: 'La alegría es esa sensación cálida que te hace querer saltar y sonreír.',
    example: 'Te sientes alegre cuando juegas con tus amigos.',
    tip: '¡Comparte tu alegría con alguien que quieras!',
  ),
  Emotion(
    name: 'Tristeza',
    emoji: '😢',
    imageAsset: 'assets/images/emociones/png/tristeza.png',
    color: Color(0xFF81D4FA),
    description: 'La tristeza nos dice que algo nos importa mucho.',
    example: 'Puedes sentir tristeza cuando extrañas a alguien.',
    tip: 'Hablar con alguien de confianza siempre ayuda.',
  ),
  Emotion(
    name: 'Furia',
    emoji: '😠',
    imageAsset: 'assets/images/emociones/png/furia.png',
    color: Color(0xFFEF5350),
    description: 'El enfado nos avisa cuando algo nos parece injusto.',
    example: 'Sientes enfado cuando no te tratan con respeto.',
    tip: 'Para, respira profundo y cuenta hasta diez.',
  ),
  Emotion(
    name: 'Miedo',
    emoji: '😨',
    imageAsset: 'assets/images/emociones/png/miedo.png',
    color: Color(0xFFCE93D8),
    description: 'El miedo nos protege ante posibles peligros.',
    example: 'Puedes sentir miedo ante algo desconocido.',
    tip: 'Habla con un adulto de confianza.',
  ),
  Emotion(
    name: 'Asco',
    emoji: '🤢',
    imageAsset: 'assets/images/emociones/png/asco.png',
    color: Color(0xFFA5D6A7),
    description: 'El asco nos avisa de algo que no nos gusta.',
    example: 'Algunos olores o comidas pueden darte asco.',
    tip: 'Puedes decir «no me gusta» con respeto.',
  ),
  Emotion(
    name: 'Ansiedad',
    emoji: '😰',
    imageAsset: 'assets/images/emociones/png/ansiedad.png',
    color: Color(0xFFFFAB40),
    description: 'La ansiedad es energía nerviosa antes de algo importante.',
    example: 'Puedes sentir ansiedad antes de una prueba.',
    tip: 'Respira lentamente: puedes superar cosas difíciles.',
  ),
  Emotion(
    name: 'Envidia',
    emoji: '😒',
    imageAsset: 'assets/images/emociones/png/envidia.png',
    color: Color(0xFF4DD0E1),
    description: 'La envidia aparece cuando deseamos algo de los demás.',
    example: 'Un amigo tiene un juguete que tú quieres.',
    tip: 'Felicita a tu amigo y piensa en lo que te hace especial.',
  ),
  Emotion(
    name: 'Vergüenza',
    emoji: '😳',
    imageAsset: 'assets/images/emociones/png/verguenza.png',
    color: Color(0xFFF48FB1),
    description: 'La vergüenza aparece cuando creemos que todos nos miran.',
    example: 'Puedes sentir vergüenza al equivocarte delante de todos.',
    tip: 'Los errores nos ayudan a aprender y crecer.',
  ),
  Emotion(
    name: 'Aburrimiento',
    emoji: '😴',
    imageAsset: 'assets/images/emociones/png/aburrimiento.png',
    color: Color(0xFF7986CB),
    description: 'El aburrimiento llega cuando nada llama nuestra atención.',
    example: 'Puedes aburrirte mientras esperas mucho tiempo.',
    tip: '¡Inventa un juego o crea algo nuevo!',
  ),
];
