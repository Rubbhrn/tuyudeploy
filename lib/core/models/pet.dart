import 'package:flutter/material.dart';

/// Animal que puede acompañar al alumno.
class Pet {
  const Pet({
    required this.name,
    required this.emoji,
    required this.description,
    this.imageAsset,
    this.sadImageAsset,
    this.normalImageAsset,
    this.happyImageAsset,
    this.accessoryOffset = Offset.zero, // <-- Nueva propiedad con valor por defecto
  });

  final String name;
  final String emoji;
  final String description;
  final String? imageAsset;
  final String? sadImageAsset;
  final String? normalImageAsset;
  final String? happyImageAsset;
  final Offset accessoryOffset; // 
}

// IMPORTANTE: Quitamos el 'const' de aquí para poder ajustar las coordenadas en caliente.
final availablePets = <Pet>[
  Pet(
    name: 'Castor',
    emoji: '🦫',
    description: 'Juguetón y valiente',
    imageAsset: 'assets/images/mascotas_registro/png/castor.png',
    sadImageAsset: 'assets/images/mascotas/Castor/castor_triste.png',
    normalImageAsset: 'assets/images/mascotas/Castor/castor_serio.png',
    happyImageAsset: 'assets/images/mascotas/Castor/castor_feliz.png',
    accessoryOffset: const Offset(0, 35), // <-- Ajusta estos valores después
  ),
  Pet(
    name: 'Capibara',
    emoji: '🦛',
    description: 'Tranquila y cariñosa',
    imageAsset: 'assets/images/mascotas_registro/png/capibara.png',
    sadImageAsset: 'assets/images/mascotas/Capibara/capibara_triste.png',
    normalImageAsset: 'assets/images/mascotas/Capibara/capibara_serio.png',
    happyImageAsset: 'assets/images/mascotas/Capibara/capibara_feliz.png',
    accessoryOffset: const Offset(0, 0),
  ),
  Pet(
    name: 'Zorro',
    emoji: '🦊',
    description: 'Curioso e ingenioso',
    imageAsset: 'assets/images/mascotas_registro/png/zorro.png',
    sadImageAsset: 'assets/images/mascotas/Zorro/zorro_triste.png',
    normalImageAsset: 'assets/images/mascotas/Zorro/zorro_serio.png',
    happyImageAsset: 'assets/images/mascotas/Zorro/zorro_feliz.png',
    accessoryOffset: const Offset(0, 0),
  ),
  Pet(
    name: 'Coneja',
    emoji: '🐰',
    description: 'Ágil y soñadora',
    imageAsset: 'assets/images/mascotas_registro/png/conejo.png',
    sadImageAsset: 'assets/images/mascotas/Conejo/conejo_triste.png',
    normalImageAsset: 'assets/images/mascotas/Conejo/conejo_serio.png',
    happyImageAsset: 'assets/images/mascotas/Conejo/conejo_feliz.png',
    accessoryOffset: const Offset(0, 0),
  ),
  Pet(
    name: 'Gata',
    emoji: '🐱',
    description: 'Creativa y observadora',
    imageAsset: 'assets/images/mascotas_registro/png/gato.png',
    sadImageAsset: 'assets/images/mascotas/Gato/gato_triste.png',
    normalImageAsset: 'assets/images/mascotas/Gato/gato_serio.png',
    happyImageAsset: 'assets/images/mascotas/Gato/gato_feliz.png',
    accessoryOffset: const Offset(0, 0),
  ),
  Pet(
    name: 'Perro',
    emoji: '🐶',
    description: 'Leal y divertido',
    imageAsset: 'assets/images/mascotas_registro/png/perro.png',
    sadImageAsset: 'assets/images/mascotas/Perro/perro_triste.png',
    normalImageAsset: 'assets/images/mascotas/Perro/perro_serio.png',
    happyImageAsset: 'assets/images/mascotas/Perro/perro_feliz.png',
    accessoryOffset: const Offset(0, 0),
  ),
  Pet(
    name: 'Oso panda',
    emoji: '🐼',
    description: 'Dulce y tranquilo',
    imageAsset: 'assets/images/mascotas_registro/png/panda.png',
    sadImageAsset: 'assets/images/mascotas/OsoPanda/panda_triste.png',
    normalImageAsset: 'assets/images/mascotas/OsoPanda/panda_serio.png',
    happyImageAsset: 'assets/images/mascotas/OsoPanda/panda_feliz.png',
    accessoryOffset: const Offset(0, 0),
  ),
  Pet(
    name: 'Oso',
    emoji: '🐻',
    description: 'Fuerte y cariñoso',
    imageAsset: 'assets/images/mascotas_registro/png/oso.png',
    sadImageAsset: 'assets/images/mascotas/Oso/oso_triste.png',
    normalImageAsset: 'assets/images/mascotas/Oso/oso_serio.png',
    happyImageAsset: 'assets/images/mascotas/Oso/oso_feliz.png',
    accessoryOffset: const Offset(0, 35), // <-- Ejemplo: El oso ya tiene el lazo ajustado abajo
  ),
  Pet(
    name: 'Koala',
    emoji: '🐨',
    description: 'Calmado y amable',
    imageAsset: 'assets/images/mascotas_registro/png/koala.png',
    sadImageAsset: 'assets/images/mascotas/Koala/koala_triste.png',
    normalImageAsset: 'assets/images/mascotas/Koala/koala_serio.png',
    happyImageAsset: 'assets/images/mascotas/Koala/koala_feliz.png',
    accessoryOffset: const Offset(0, 0),
  ),
  Pet(
    name: 'León',
    emoji: '🦁',
    description: 'Valiente y curioso',
    imageAsset: 'assets/images/mascotas_registro/png/leon.png',
    sadImageAsset: 'assets/images/mascotas/Leon/leon_triste.png',
    normalImageAsset: 'assets/images/mascotas/Leon/leon_serio.png',
    happyImageAsset: 'assets/images/mascotas/Leon/leon_feliz.png',
    accessoryOffset: const Offset(0, 0),
  ),
  Pet(
    name: 'Pingüino',
    emoji: '🐧',
    description: 'Alegre y compañero',
    imageAsset: 'assets/images/mascotas/Pinguino/pinguino_serio.png',
    sadImageAsset: 'assets/images/mascotas/Pinguino/pinguino_triste.png',
    normalImageAsset: 'assets/images/mascotas/Pinguino/pinguino_serio.png',
    happyImageAsset: 'assets/images/mascotas/Pinguino/pinguino_feliz.png',
    accessoryOffset: const Offset(0, 0),
  ),
  Pet(
    name: 'Tortuga',
    emoji: '🐢',
    description: 'Paciente y sabia',
    imageAsset: 'assets/images/mascotas/tortuga/tortuga_serio.png',
    sadImageAsset: 'assets/images/mascotas/tortuga/tortuga_triste.png',
    normalImageAsset: 'assets/images/mascotas/tortuga/tortuga_serio.png',
    happyImageAsset: 'assets/images/mascotas/tortuga/tortuga_feliz.png',
    accessoryOffset: const Offset(0, 0),
  ),
  Pet(
    name: 'Mapache',
    emoji: '🦝',
    description: 'Curioso y aventurero',
    imageAsset: 'assets/images/mascotas_registro/png/mapache.png',
    sadImageAsset: 'assets/images/mascotas/Mapache/mapache_triste.png',
    normalImageAsset: 'assets/images/mascotas/Mapache/mapache_serio.png',
    happyImageAsset: 'assets/images/mascotas/Mapache/mapache_feliz.png',
    accessoryOffset: const Offset(0, 0),
  ),
  Pet(
    name: 'Rana',
    emoji: '🐸',
    description: 'Alegre y saltarina',
    imageAsset: 'assets/images/mascotas_registro/png/rana.png',
    sadImageAsset: 'assets/images/mascotas/Rana/rana_triste.png',
    normalImageAsset: 'assets/images/mascotas/Rana/rana_serio.png',
    happyImageAsset: 'assets/images/mascotas/Rana/rana_feliz.png',
    accessoryOffset: const Offset(0, 0),
  ),
];