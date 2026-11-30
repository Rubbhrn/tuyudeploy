/// Hueco de la mascota donde va cada accesorio y rutas de sus imágenes.
///
/// Las imágenes "puestas" están dibujadas sobre el mismo marco que las
/// mascotas (512x584), así que se superponen tal cual y encajan en cualquier
/// animal sin desplazamientos.
library;

/// Devuelve el hueco que ocupa el accesorio: head, face, neck, clothes,
/// wrist, sticker o background.
String accessorySlotFor(String id) {
  if (id.startsWith('bg-')) return 'background';
  if ([
    'cap',
    'crown',
    'firefighterHat',
    'pirateHat',
    'wizardHat',
    'santaHat',
    'antlers',
  ].contains(id)) {
    return 'head';
  }
  if ([
    'glasses',
    'sunglasses',
    'roundGlasses',
    'heartGlasses',
    'starGlasses',
    'goggles',
  ].contains(id)) {
    return 'face';
  }
  if ([
    'collar',
    'rainbowCollar',
    'cubanChain',
    'pearlCollar',
    'chain67',
    'christmasScarf',
  ].contains(id)) {
    return 'neck';
  }
  if ([
    'shirt',
    'firefighterSuit',
    'pirateCoat',
    'hoodie',
    'pajamas',
    'christmasJumper',
  ].contains(id)) {
    return 'clothes';
  }
  if (['watch', 'digitalWatch', 'sportWatch', 'rainbowWatch'].contains(id)) {
    return 'wrist';
  }
  if ([
    'stickers',
    'sticker67',
    'spaceStickers',
    'flowerStickers',
    'snowStickers',
  ].contains(id)) {
    return 'sticker';
  }
  return id;
}

/// Orden de dibujado sobre la mascota: de atrás hacia delante.
const accessoryLayerOrder = [
  'clothes',
  'neck',
  'sticker',
  'wrist',
  'face',
  'head',
];

const _slotFolder = {
  'head': 'cabeza',
  'face': 'gafas',
  'neck': 'cuello',
  'clothes': 'ropa',
  'wrist': 'relojes',
  'sticker': 'pegatinas',
  'background': 'fondos',
};

const _root = 'assets/images/accesorios';

/// Nombre de fichero: `firefighterHat` -> `firefighter_hat`, `bg-city` -> `city`.
String _fileName(String id) {
  if (id.startsWith('bg-')) return id.substring(3);
  return id
      .replaceAllMapped(RegExp(r'(?<!^)([A-Z]|\d+)'), (m) => '_${m[1]}')
      .toLowerCase();
}

String? _folder(String id) => _slotFolder[accessorySlotFor(id)];

/// Icono para la tienda (cuadrado, recortado).
String? accessoryIconAsset(String id) {
  final folder = _folder(id);
  return folder == null ? null : '$_root/$folder/png/${_fileName(id)}.png';
}

/// Escena completa (apaisada) que se pinta detrás de la mascota, o null si
/// el id no es un fondo.
String? accessorySceneAsset(String id) => id.startsWith('bg-')
    ? '$_root/fondos/escena/${_fileName(id)}.png'
    : null;

/// Imagen para superponer a la mascota, o null si no se lleva puesto
/// (los fondos no se dibujan sobre la mascota).
String? accessoryWornAsset(String id) {
  final slot = accessorySlotFor(id);
  if (slot == 'background') return null;
  final folder = _slotFolder[slot];
  return folder == null ? null : '$_root/$folder/puesto/${_fileName(id)}.png';
}
