import 'dart:async';
import 'dart:math' as math;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

import '../../core/models/accessory.dart';
import '../../core/services/background_music_service.dart';
import '../../core/services/tap_sound_service.dart';
import '../../core/models/emotion.dart';
import '../../core/models/game_state.dart';
import '../../core/models/pet.dart';
import '../../core/models/school_stage.dart';
import '../../core/models/user.dart';
import '../../shared/widgets/emotion_picture.dart';
import '../../shared/widgets/pet_mood_picture.dart';
import '../../shared/widgets/tic_tac_toe_logo.dart';
import '../collection/pet_name_model.dart';
import '../collection/pet_name_view.dart';
import '../games/game_view.dart';
import 'home_controller.dart';

const _ink = Color.fromARGB(255, 255, 254, 255);
const _panel = Color(0xFF211957);
const _line = Color(0x44FFFFFF);
const _gold = Color(0xFFFFD54F);
const _lockedItemGrayscale = ColorFilter.matrix(<double>[
  0.2126,
  0.7152,
  0.0722,
  0,
  0,
  0.2126,
  0.7152,
  0.0722,
  0,
  0,
  0.2126,
  0.7152,
  0.0722,
  0,
  0,
  0,
  0,
  0,
  1,
  0,
]);

@Preview(name: 'Inicio', group: 'TuYu', size: Size(390, 844))
Widget previewHomeView() => MaterialApp(
  debugShowCheckedModeBanner: false,
  theme: ThemeData(
    useMaterial3: true,
    fontFamily: 'Fredoka',
    scaffoldBackgroundColor: Color(0xFF171333),
    colorScheme: ColorScheme.fromSeed(
      seedColor: Color(0xFFAAA4E8),
      brightness: Brightness.dark,
    ),
  ),
  home: HomeView(
    user: User(
      name: 'Alex',
      pet: Pet(name: 'Castor', emoji: '🦫', description: 'Juguetón y valiente'),
      schoolStage: SchoolStage('1.º, 2.º y 3.º de Primaria'),
      teacherEmail: '',
    ),
  ),
);

class HomeView extends StatefulWidget {
  const HomeView({super.key, required this.user, this.initialGameState});
  final User user;
  final GameState? initialGameState;
  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  late final HomeController controller;
  final AudioPlayer _mascotAudioPlayer = AudioPlayer();
  bool _purchaseDialogOpen = false;
  int checkInStage = 0;

  /// Menú SOS desplegado encima de la barra inferior.
  bool _sosMenuOpen = false;
  int checkInEmotion = 0;
  int checkInQuestion = 0;
  String? checkInAnswer;
  final Set<int> checkInStickers = {};
  final List<(String, String)> checkInAnswers = [];
  final TextEditingController _emotionNotes = TextEditingController();
  @override
  void initState() {
    super.initState();
    controller = HomeController(
      widget.initialGameState ??
          GameState(
            playerName: widget.user.name,
            avatarIdx: availablePets
                .indexWhere((pet) => pet.name == widget.user.pet.name)
                .clamp(0, availablePets.length - 1),
            mascotName: widget.user.mascotName,
            grade: widget.user.schoolStage.label.startsWith('1')
                ? 'lower'
                : 'upper',
            teacherEmail: widget.user.teacherEmail,
          ),
    );
    unawaited(
      controller.restoreSettings().then((_) {
        TapSoundService.instance.setEnabled(controller.preference('Sonido'));
        return BackgroundMusicService.instance.setEnabled(
          controller.preference('Música'),
        );
      }),
    );
  }

  @override
  void dispose() {
    unawaited(_mascotAudioPlayer.dispose());
    controller.dispose();
    _emotionNotes.dispose();
    super.dispose();
  }

  void _playMascotSound() {
    if (controller.preference('Sonido')) {
      unawaited(_mascotAudioPlayer.play(AssetSource('audio/ruleta.mp3')));
    }
  }

  void _toggleSosMenu() => setState(() => _sosMenuOpen = !_sosMenuOpen);

  void _closeSosMenu() => setState(() => _sosMenuOpen = false);

  void _openSosOption(String activity) {
    setState(() => _sosMenuOpen = false);
    controller.openActivity(activity);
  }

  void _openCheckIn([int? emotion]) {
    setState(() {
      checkInStage = emotion == null ? 0 : 1;
      checkInEmotion = emotion ?? 0;
      checkInQuestion = 0;
      checkInAnswer = null;
      checkInStickers.clear();
      checkInAnswers.clear();
      _emotionNotes.clear();
    });
    controller.openOverlay('checkin');
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: controller,
    builder: (context, _) => Theme(
      data: Theme.of(context).copyWith(
        textTheme: Theme.of(context).textTheme
            .apply(fontSizeFactor: controller.model.largeText ? 1.12 : 1),
      ),
      child: MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(controller.model.largeText ? 1.12 : 1),
        ),
        child: Scaffold(
          backgroundColor: const Color(0xFF171333),
          body: SafeArea(
            child: LayoutBuilder(
              builder: (context, viewport) => Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: 420,
                    maxHeight: viewport.maxHeight - 16,
                  ),
                  child: Container(
                    margin: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF302858), Color(0xFF202B5B)],
                      ),
                      border: Border.all(
                        color: const Color(0xFF55527B),
                        width: 1.2,
                      ),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(21),
                      child: Column(
                        children: [
                          _TopBar(
                            game: controller.game,
                            onStars: () => controller.selectTab('Colección'),
                            onSettings: () =>
                                controller.openOverlay('settings'),
                          ),
                          if (controller.persistenceError != null)
                            MaterialBanner(
                              content: const Text(
                                'No se pudieron guardar los cambios. Comprueba el almacenamiento.',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      unawaited(controller.retryPersistence()),
                                  child: const Text('Reintentar'),
                                ),
                              ],
                            ),
                          Expanded(
                            child: Stack(
                              children: [
                                Positioned.fill(
                                  child: Center(
                                    child: ConstrainedBox(
                                      constraints: const BoxConstraints(
                                        maxWidth: 420,
                                      ),
                                      child: _content(),
                                    ),
                                  ),
                                ),
                                if (_sosMenuOpen &&
                                    controller.activity == null &&
                                    controller.overlay == null)
                                  Positioned.fill(
                                    child: _SosMenu(
                                      onClose: _closeSosMenu,
                                      onExpress: () => _openSosOption('sos'),
                                      onTeacher: () =>
                                          _openSosOption('sos-teacher'),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          if (controller.activity == null &&
                              controller.overlay == null)
                            _BottomNav(
                              active: controller.tab,
                              onSelect: controller.selectTab,
                              onSos: _toggleSosMenu,
                              onEmotions: _openCheckIn,
                              showSos: controller.game.grade != 'lower',
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _content() {
    if (controller.activity case final id?) {
      return GameView(key: ValueKey(id), id: id, controller: controller);
    }
    if (controller.overlay case final id?) return _overlay(id);
    return switch (controller.tab) {
      'Juegos' => _games(),
      'Colección' => _collection(),
      'Perfil' => _profile(),
      _ => _home(),
    };
  }

  Widget _home() {
    final game = controller.game;
    final backgrounds = game.equippedAccessories
        .where(
          (id) =>
              id.startsWith('bg-') && _requiredPetLevel(id) <= game.mascotLevel,
        )
        .toList();
    final backgroundId = backgrounds.isEmpty ? null : backgrounds.first;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
      children: [
        _card(
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('NIVEL DE TU MASCOTA', style: _eyebrow),
                        Text(
                          'Nivel ${game.mascotLevel}/${GameState.maxMascotLevel}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: _display(24),
                        ),
                        Text(
                          game.mascotRank,
                          style: const TextStyle(
                            color: Color(0xFFFFD54F),
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _pill('${game.experience} XP', const Color(0xFF81D4FA)),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: LinearProgressIndicator(
                  value:
                      game.mascotLevelProgress /
                      GameState.experienceForNextLevel(game.mascotLevel),
                  minHeight: 10,
                  backgroundColor: Colors.white12,
                  color: const Color(0xFFCE93D8),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                game.nextMascotRank == null
                    ? '¡Nivel máximo alcanzado! ${game.mascotRank} para siempre.'
                    : 'A ${game.experienceToNextMascotLevel} XP de '
                          '${game.nextMascotRank}',
                style: const TextStyle(
                  color: Color(0xFFD8D0FF),
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                game.mascotLevel >= GameState.maxMascotLevel
                    ? '¡Todas las recompensas desbloqueadas!'
                    : 'Siguiente: Nivel ${game.mascotLevel + 1} · '
                          '${_mascotTitle(game.mascotLevel + 1, game.grade)} + '
                          '${_levelRewardAccessoryName(game.mascotLevel + 1)}',
                style: const TextStyle(
                  color: Color(0xFFFFE082),
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                '¡${game.mascotName} tiene ganas de jugar contigo!',
                textAlign: TextAlign.center,
                style: _display(22),
              ),
              const SizedBox(height: 4),
              _mascotTitleBadge(game.mascotLevel, game.grade),
              const SizedBox(height: 4),
              const Text(
                'Cada actividad le ayuda a aprender y evolucionar.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white, fontSize: 12),
              ),
              const SizedBox(height: 10),
              Container(
                height: 210,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: _line),
                  gradient: _landscapeGradient(backgroundId),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (backgroundId != null)
                      if (accessorySceneAsset(backgroundId) case final scene?)
                        Image.asset(
                          scene,
                          fit: BoxFit.cover,
                          alignment: Alignment.bottomCenter,
                          excludeFromSemantics: true,
                          errorBuilder: (context, error, stackTrace) =>
                              const SizedBox.shrink(),
                        ),
                    Center(
                      child: _InteractiveMascot(
                        petIndex: game.avatarIdx,
                        level: game.mascotLevel,
                        grade: game.grade,
                        onReaction: _playMascotSound,
                        child: _Mascot(
                          index: game.avatarIdx,
                          mood: game.mascotMood,
                          size: 160,
                          level: game.mascotLevel,
                          equipped: game.equippedAccessories,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Bienestar · ${game.wellbeing}%',
                style: const TextStyle(
                  color: Color(0xFFC9B8FF),
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 7),
              LinearProgressIndicator(
                value: game.wellbeing / 100,
                backgroundColor: Colors.white12,
                color: const Color(0xFFF48FB1),
                minHeight: 7,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _gradientButton(
          '¿Cómo puedo ayudar a ${game.mascotName}?',
          () => controller.selectTab('Juegos'),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _quickAction(
                '💭',
                '¿Cómo me siento?',
                _openCheckIn,
                const Color(0xFFCE93D8),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _quickAction(
                '🎵',
                'Música tranquila',
                () => controller.openActivity('music'),
                const Color(0xFF81D4FA),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (game.grade != 'lower') ...[
          const Text(
            'Tus emociones son v\u00e1lidas. Elige una para hacer tu registro de hoy:',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 3,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 1.05,
            children: [
              for (var index = 0; index < emotions.length; index++)
                InkWell(
                  onTap: () => _openCheckIn(index),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    decoration: BoxDecoration(
                      color: emotions[index].color.withValues(alpha: .12),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: emotions[index].color.withValues(alpha: .4),
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        EmotionPicture(emotion: emotions[index], size: 48),
                        const SizedBox(height: 3),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                          child: Text(
                            emotions[index].name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _games() {
    final grade = controller.game.grade;
    final list = <(String, String, String, String, int)>[
      ('train', '🚂', 'El tren de las emociones', 'Memoriza los vagones', 0),
      (
        'roulette',
        '✨',
        'Desbloquea una emoción',
        'Un reto diario de reconocimiento',
        4,
      ),
      (
        'detective',
        '🕵️',
        'Detective de emociones',
        'Descubre cómo se sienten',
        0,
      ),
      ('semaforo', '🚦', 'Semáforo de calma', 'Para, respira y elige', 2),
      ('lab', '🌬️', 'Respiración', 'Respira y encuentra la calma', 1),
      ('music', '🎵', 'Música para ti', 'Sonidos para relajarte', 0),
      (
        'movement',
        '🤸',
        '¡Muévete como yo!',
        'Imita movimientos divertidos',
        0,
      ),
      (
        'proverbs',
        '📖',
        'El refranero divertido',
        'Completa refranes fáciles',
        0,
      ),
      ('tictactoe', '⭕', 'Tres en raya', 'Juega con tus emociones', 0),
    ];
    final groups = <String, List<(String, String, String, String, int)>>{};
    for (final item in list) {
      final key = item.$5 == 1 || item.$5 == 2
          ? 'Relajación y bienestar'
          : item.$5 == 4
          ? 'Conoce tus emociones'
          : item.$1 == 'train' || item.$1 == 'tictactoe'
          ? 'Memoria y atención'
          : item.$1 == 'movement' || item.$1 == 'proverbs'
          ? 'Diversión y movimiento'
          : 'Conoce tus emociones';
      groups.putIfAbsent(key, () => []).add(item);
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
      children: [
        Text('Juegos y actividades', style: _display(26)),
        const Text(
          'Aprende, practica y cuídate a tu ritmo.',
          style: TextStyle(color: Colors.white),
        ),
        for (final entry in groups.entries) ...[
          Padding(
            padding: const EdgeInsets.only(top: 18, bottom: 8),
            child: Text(
              entry.key.toUpperCase(),
              style: _eyebrow.copyWith(color: const Color(0xFFB6B4FF)),
            ),
          ),
          for (final item in entry.value)
            _gameTile(
              item.$1,
              item.$2,
              item.$3,
              grade == 'lower' ? item.$4 : 'Un reto para aprender y practicar',
              _gameColor(item.$1),
            ),
        ],
      ],
    );
  }

  Widget _gameTile(
    String id,
    String emoji,
    String title,
    String subtitle,
    Color color,
  ) => Padding(
    padding: const EdgeInsets.only(bottom: 9),
    child: Material(
      color: color.withValues(alpha: .13),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: () => controller.openActivity(id),
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: color.withValues(alpha: .45)),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: .2),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Center(
                  child: id == 'tictactoe'
                      ? const TicTacToeLogo(size: 32)
                      : Text(emoji, style: const TextStyle(fontSize: 26)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: const TextStyle(fontSize: 11, color: Colors.white),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.white),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _collection() {
    final game = controller.game;
    final items = <(String, String, int)>[
      ('cap', '🧢', 8),
      ('crown', '👑', 18),
      ('firefighterHat', '🪖', 24),
      ('pirateHat', '🏴‍☠️', 28),
      ('wizardHat', '🪄', 32),
      ('collar', '🎀', 7),
      ('rainbowCollar', '🌈', 18),
      ('cubanChain', '⛓️', 42),
      ('pearlCollar', '📿', 35),
      ('chain67', '67', 167),
      ('watch', '⌚', 10),
      ('digitalWatch', '⌚', 16),
      ('sportWatch', '⌚', 22),
      ('rainbowWatch', '🌈', 30),
      ('shirt', '👕', 15),
      ('firefighterSuit', '🧑‍🚒', 38),
      ('pirateCoat', '🧥', 40),
      ('hoodie', '🧥', 24),
      ('pajamas', '🌙', 20),
      ('stickers', '✨', 6),
      ('sticker67', '67', 67),
      ('spaceStickers', '🌠', 12),
      ('flowerStickers', '🌸', 10),
      ('glasses', '🤓', 12),
      ('sunglasses', '😎', 14),
      ('roundGlasses', '👓', 16),
      ('heartGlasses', '💖', 20),
      ('starGlasses', '🌟', 24),
      ('goggles', '🤿', 28),
      ('santaHat', '🎅', 22),
      ('antlers', '🦌', 26),
      ('christmasScarf', '🧣', 18),
      ('christmasJumper', '🎄', 34),
      ('snowStickers', '❄️', 14),
      ('bg-meadow', '🌳', 0),
      ('bg-sunset', '🌇', 8),
      ('bg-city', '🌆', 12),
      ('bg-forest', '🌲', 18),
      ('bg-beach', '🏖️', 20),
      ('bg-mountains', '🏔️', 24),
      ('bg-garden', '🌷', 26),
      ('bg-snow', '❄️', 34),
      ('bg-underwater', '🐠', 38),
      ('bg-space', '🌌', 42),
      ('bg-volcano', '🌋', 58),
      ('bg-candy', '🍬', 67),
    ];
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(child: Text('Mi colección', style: _display(26))),
            _pill('⭐ ${game.starBalance}', _gold),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Personaliza a ${game.mascotName} y su mundo.',
          style: const TextStyle(color: Colors.white),
        ),
        const SizedBox(height: 14),
        _card(
          Column(
            children: [
              _InteractiveMascot(
                petIndex: game.avatarIdx,
                level: game.mascotLevel,
                grade: game.grade,
                onReaction: _playMascotSound,
                child: _Mascot(
                  index: game.avatarIdx,
                  mood: game.mascotMood,
                  size: 128,
                  level: game.mascotLevel,
                  equipped: game.equippedAccessories,
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(game.mascotName, style: _display(20)),
                  IconButton(
                    tooltip: 'Cambiar nombre',
                    visualDensity: VisualDensity.compact,
                    onPressed: () => showDialog<bool>(
                      context: context,
                      builder: (_) => PetNameView(homeController: controller),
                    ),
                    icon: const Icon(Icons.edit, size: 18, color: Colors.white),
                  ),
                ],
              ),
              _mascotTitleBadge(game.mascotLevel, game.grade),
              const SizedBox(height: 4),
              Text(
                'Nivel ${game.mascotLevel}/${GameState.maxMascotLevel} · ${game.mascotRank} · '
                '${game.ownedAccessories.length} objetos',
                style: const TextStyle(color: Colors.white),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text('Emociones por descubrir', style: _display(19)),
        const SizedBox(height: 4),
        Text(
          'Colecciona las nueve emociones jugando.',
          style: const TextStyle(color: Colors.white, fontSize: 12),
        ),
        const SizedBox(height: 9),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: emotions.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: .92,
          ),
          itemBuilder: (context, index) {
            final emotion = emotions[index];
            final discovered = game.unlockedEmotions.contains(index);
            return InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => _showEmotionLearning(context, emotion),
              child: Container(
                decoration: BoxDecoration(
                  color: discovered
                      ? emotion.color.withValues(alpha: .13)
                      : _panel,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: emotion.color.withValues(
                      alpha: discovered ? .45 : .2,
                    ),
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Opacity(
                      opacity: discovered ? 1 : .42,
                      child: EmotionPicture(emotion: emotion, size: 56),
                    ),
                    const SizedBox(height: 3),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: Text(
                        discovered ? emotion.name : 'Por descubrir',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    if (!discovered)
                      const Icon(
                        Icons.lock_outline,
                        size: 12,
                        color: Colors.white,
                      ),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 20),
        Text('Objetos para desbloquear', style: _display(19)),
        const SizedBox(height: 4),
        const Text(
          'Gana estrellas jugando y viste a tu mascota.',
          style: TextStyle(color: Colors.white, fontSize: 12),
        ),
        for (final category in _shopCategories) ...[
          _shopSection(
            category,
            items
                .where((item) => controller.slotOf(item.$1) == category.$1)
                .toList()
              ..sort((a, b) => a.$3.compareTo(b.$3)),
          ),
        ],
      ],
    );
  }

  /// Categorías de la tienda en el orden en que se muestran:
  /// (slot del controlador, icono, título).
  static const _shopCategories = <(String, String, String)>[
    ('head', '🧢', 'Gorras y sombreros'),
    ('face', '🤓', 'Gafas'),
    ('neck', '🎀', 'Cuello'),
    ('clothes', '👕', 'Parte de arriba'),
    ('wrist', '⌚', 'Relojes'),
    ('sticker', '✨', 'Pegatinas'),
    ('background', '🏞️', 'Fondos'),
  ];

  Widget _shopSection(
    (String, String, String) category,
    List<(String, String, int)> items,
  ) {
    if (items.isEmpty) return const SizedBox.shrink();
    final game = controller.game;
    final owned = items
        .where((item) => game.ownedAccessories.contains(item.$1))
        .length;
    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(category.$2, style: const TextStyle(fontSize: 20)),
              const SizedBox(width: 8),
              Expanded(child: Text(category.$3, style: _display(17))),
              Text(
                '$owned/${items.length}',
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: items.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 9,
              crossAxisSpacing: 9,
              childAspectRatio: 1.45,
            ),
            itemBuilder: (context, index) => _shopItem(items[index]),
          ),
        ],
      ),
    );
  }

  Widget _shopItem((String, String, int) item) {
    final game = controller.game;
    final requiredLevel = _requiredPetLevel(item.$1);
    final locked = game.mascotLevel < requiredLevel;
    final owned = game.ownedAccessories.contains(item.$1);
    final equipped = !locked && game.equippedAccessories.contains(item.$1);
    return InkWell(
      onTap: locked ? null : () => _handleShopTap(item),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: locked ? const Color(0xFF333333) : _panel,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: locked
                ? const Color(0xFF777777)
                : equipped
                ? _gold
                : _line,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                SizedBox(
                  width: 44,
                  height: 44,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      if (locked)
                        ColorFiltered(
                          colorFilter: _lockedItemGrayscale,
                          child: _accessoryIcon(item.$1, item.$2, 44),
                        )
                      else
                        _accessoryIcon(item.$1, item.$2, 44),
                      if (locked)
                        Container(
                          width: 27,
                          height: 27,
                          decoration: const BoxDecoration(
                            color: Color(0xCC171333),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.lock,
                            size: 16,
                            color: Colors.white,
                          ),
                        ),
                    ],
                  ),
                ),
                const Spacer(),
                if (!owned && !locked)
                  const Icon(
                    Icons.lock_outline,
                    size: 16,
                    color: Colors.white54,
                  ),
              ],
            ),
            const Spacer(),
            Text(
              _accessoryName(item.$1),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: locked ? Colors.white60 : Colors.white,
              ),
            ),
            Text(
              locked
                  ? 'Nivel $requiredLevel para desbloquear'
                  : equipped
                  ? 'Puesto'
                  : owned
                  ? 'Toca para poner'
                  : '⭐ ${item.$3}',
              style: TextStyle(
                fontSize: 11,
                color: locked
                    ? Colors.white54
                    : equipped
                    ? _gold
                    : Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleShopTap((String, String, int) item) async {
    if (_purchaseDialogOpen) return;
    if (controller.game.ownedAccessories.contains(item.$1)) {
      controller.toggle(item.$1);
      return;
    }
    _purchaseDialogOpen = true;
    try {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('¿Quieres comprarlo?'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _accessoryIcon(item.$1, item.$2, 72),
              const SizedBox(height: 10),
              Text(_accessoryName(item.$1)),
              const SizedBox(height: 6),
              Text('Cuesta ⭐ ${item.$3} estrellas'),
              Text('Tienes ⭐ ${controller.game.starBalance} estrellas'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Confirmar compra'),
            ),
          ],
        ),
      );
      if (!mounted || confirmed != true) return;
      if (controller.game.starBalance < item.$3 ||
          !controller.buy(item.$1, item.$3)) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('¡Te faltan estrellas!')));
      }
    } finally {
      _purchaseDialogOpen = false;
    }
  }

  Widget _profile() {
    final game = controller.game;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Mi perfil', style: _display(26)),
        const SizedBox(height: 14),
        _card(
          Column(
            children: [
              _Mascot(
                index: game.avatarIdx,
                mood: game.mascotMood,
                size: 125,
                level: game.mascotLevel,
                equipped: game.equippedAccessories,
              ),
              Text(game.playerName, style: _display(24)),
              Text(
                'Compañero: ${game.mascotName}',
                style: const TextStyle(color: Colors.white),
              ),
              const SizedBox(height: 12),
              Text(
                game.grade == 'lower'
                    ? '1.º, 2.º y 3.º de Primaria'
                    : '4.º, 5.º y 6.º de Primaria',
                style: const TextStyle(color: Colors.white),
              ),
              const SizedBox(height: 8),
              _pill('⭐ ${game.starBalance} estrellas', _gold),
              const SizedBox(height: 8),
              Text(
                'Nivel ${game.mascotLevel}/${GameState.maxMascotLevel} · ${game.mascotRank} · '
                '${game.experience} XP',
                style: const TextStyle(color: Colors.white),
              ),
              const SizedBox(height: 8),
              Text(
                '${game.completedGames.length} actividades completadas',
                style: const TextStyle(color: Colors.white),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _settingsButton(
          'Ajustes',
          Icons.settings,
          () => controller.openOverlay('settings'),
        ),
        _settingsButton('¿Cómo me siento?', Icons.mood, _openCheckIn),
        if (game.grade != 'lower')
          _settingsButton('Hablar con TuYu', Icons.favorite, _toggleSosMenu),
        const SizedBox(height: 12),
        Text('Mi registro emocional', style: _display(18)),
        const SizedBox(height: 8),
        _card(
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: game.currentEmotion == null
                ? [
                    const Text(
                      'Todavía no has registrado una emoción.',
                      style: TextStyle(color: Colors.white),
                    ),
                  ]
                : [
                    Text(
                      emotionCheckInSentence(emotions[game.currentEmotion!]),
                      style: const TextStyle(color: Colors.white),
                    ),
                  ],
          ),
        ),
      ],
    );
  }

  Widget _overlay(String id) => switch (id) {
    'settings' => ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            IconButton(
              onPressed: controller.back,
              icon: const Icon(Icons.arrow_back),
            ),
            Text('Ajustes', style: _display(24)),
          ],
        ),
        const SizedBox(height: 10),
        _card(
          Column(
            children: [
              _switchRow('Sonido', controller.preference('Sonido')),
              _switchRow('Música', controller.preference('Música')),
              _switchRow('Texto grande', controller.preference('Texto grande')),
              _switchRow(
                'Reducir movimiento',
                controller.preference('Reducir movimiento'),
              ),
              _switchRow(
                'Alto contraste',
                controller.preference('Alto contraste'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _card(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Perfil del alumno', style: _display(18)),
              const SizedBox(height: 10),
              Text('Nombre: ${controller.game.playerName}'),
              Text('Mascota: ${controller.game.mascotName}'),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _petChanger(),
        const SizedBox(height: 14),
        _gradientButton('Volver a mi aventura', controller.back),
      ],
    ),
    _ => _checkin(),
  };

  /// Tarjeta de Ajustes para cambiar de mascota pagando estrellas.
  Widget _petChanger() {
    final game = controller.game;
    const price = HomeController.petChangePrice;
    final canPay = game.starBalance >= price;
    final current =
        availablePets[game.avatarIdx.clamp(0, availablePets.length - 1)];
    return _card(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text('Cambiar de mascota', style: _display(18))),
              _pill('⭐ $price', _gold),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            canPay
                ? 'Elige un nuevo compañero. Dejarás de tener a '
                      '${game.mascotName} (${current.name}).'
                : 'Necesitas $price estrellas para cambiar de mascota. '
                      'Tienes ${game.starBalance}.',
            style: const TextStyle(color: Colors.white, fontSize: 12),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < availablePets.length; i++)
                if (i != game.avatarIdx)
                  Opacity(
                    opacity: canPay ? 1 : .4,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: canPay ? () => _confirmPetChange(i) : null,
                      child: Container(
                        width: 74,
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: .06),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: _line),
                        ),
                        child: Column(
                          children: [
                            PetMoodPicture(
                              pet: availablePets[i],
                              mood: 'happy',
                              size: 54,
                            ),
                            Text(
                              availablePets[i].name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _confirmPetChange(int index) async {
    final pet = availablePets[index];
    final game = controller.game;
    final nameController = TextEditingController(text: pet.name);
    String? nameError;
    String? selectedName;
    try {
      selectedName = await showDialog<String>(
        context: context,
        builder: (dialogContext) => StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            void submitName() {
              final error = PetNameModel.validateName(nameController.text);
              if (error != null) {
                setDialogState(() => nameError = error);
                return;
              }
              Navigator.pop(dialogContext, nameController.text.trim());
            }

            return AlertDialog(
              backgroundColor: _panel,
              title: Text('¿Cambiar a ${pet.name}?'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    PetMoodPicture(pet: pet, mood: 'happy', size: 110),
                    const SizedBox(height: 8),
                    Text(
                      'Cuesta ${HomeController.petChangePrice} estrellas y '
                      'dejarás de tener a ${game.mascotName}. Tus accesorios, '
                      'nivel y estrellas restantes se mantienen.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: nameController,
                      autofocus: true,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.done,
                      decoration: InputDecoration(
                        labelText: 'Nombre de tu mascota',
                        errorText: nameError,
                        border: const OutlineInputBorder(),
                      ),
                      onChanged: (_) {
                        if (nameError != null) {
                          setDialogState(() => nameError = null);
                        }
                      },
                      onSubmitted: (_) => submitName(),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancelar'),
                ),
                FilledButton(
                  onPressed: submitName,
                  child: const Text('Cambiar'),
                ),
              ],
            );
          },
        ),
      );
    } finally {
      nameController.dispose();
    }
    if (selectedName == null || !mounted) return;
    final changed = controller.changePet(index, selectedName);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          changed
              ? '¡$selectedName es tu nuevo compañero!'
              : 'No tienes estrellas suficientes.',
        ),
      ),
    );
  }

  Widget _checkin() {
    final mainEmotions = controller.game.grade == 'lower'
        ? List<int>.generate(emotions.length, (index) => index)
        : const [0, 1, 2, 5, 3];
    final emotion = emotions[checkInEmotion];
    final guide = switch (checkInEmotion) {
      0 => (
        'Es bonito disfrutar de los momentos que nos hacen felices.',
        [
          'Contárselo a alguien',
          'Guardar este recuerdo',
          'Compartir una sonrisa',
        ],
      ),
      1 => (
        'Está bien estar triste. Hablar con alguien puede ayudar.',
        [
          'Hacer un dibujo',
          'Hablar con alguien de confianza',
          'Descansar un momento',
        ],
      ),
      2 => (
        'Enfadarse es normal. Podemos parar y pensar qué necesitamos.',
        [
          'Respirar despacio',
          'Contar qué me ha enfadado',
          'Pensar una solución',
        ],
      ),
      5 => (
        'Vamos poco a poco y respiremos con calma.',
        ['Mirar 3 cosas', 'Escuchar 2 sonidos', 'Tomar 1 respiración lenta'],
      ),
      _ => (
        'No tienes que enfrentarte a todo tú solo.',
        [
          'Pensar quién puede ayudarme',
          'Contárselo a un adulto',
          'Hacer una pausa tranquila',
        ],
      ),
    };
    final options = checkInQuestion == 0
        ? const [
            'Algo en el cole',
            'Algo en casa',
            'Algo con mis amigos',
            'No lo sé',
            'Prefiero no contarlo',
          ]
        : const [
            'Quiero hablar de ello',
            'Quiero estar tranquilo',
            'Quiero jugar un rato',
            'Quiero pedir ayuda',
            'Todavía no lo sé',
          ];
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            IconButton(
              onPressed: () {
                if (checkInStage == 0 || checkInStage == 4) {
                  controller.back();
                } else {
                  setState(() => checkInStage = 0);
                }
              },
              icon: const Icon(Icons.arrow_back),
            ),
            Expanded(child: Text('Mi momento emocional', style: _display(22))),
            TextButton(onPressed: controller.back, child: const Text('Salir')),
          ],
        ),
        if (checkInStage == 0) ...[
          Text(
            '¿Cómo te sientes hoy?',
            style: _display(25),
            textAlign: TextAlign.center,
          ),
          const Padding(
            padding: EdgeInsets.all(8),
            child: Text(
              '¡Todas las emociones son importantes!',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFFFFD54F),
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            childAspectRatio: 1.6,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            children: [
              for (final index in mainEmotions)
                InkWell(
                  onTap: () => setState(() {
                    checkInEmotion = index;
                    checkInStage = 1;
                    checkInQuestion = 0;
                    checkInAnswers.clear();
                    checkInStickers.clear();
                    checkInAnswer = null;
                    _emotionNotes.clear();
                  }),
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    decoration: BoxDecoration(
                      color: emotions[index].color.withValues(alpha: .15),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: emotions[index].color.withValues(alpha: .5),
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        EmotionPicture(emotion: emotions[index], size: 54),
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              emotions[index].name,
                              maxLines: 1,
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: controller.back,
            child: const Text('Ahora no quiero elegir'),
          ),
        ] else if (checkInStage == 1) ...[
          Center(child: EmotionPicture(emotion: emotion, size: 112)),
          Text(
            checkInQuestion == 0
                ? '¿Qué ha pasado que te hace sentir ${emotion.name.toLowerCase()}?'
                : '¿Qué te ayudaría a sentirte acompañado ahora?',
            style: _display(20),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 14),
          for (final option in options)
            Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: _settingsButton(option, Icons.chat_bubble_outline, () {
                setState(() {
                  checkInAnswer = option;
                  checkInAnswers.add((
                    checkInQuestion == 0
                        ? '¿Qué ha pasado que te hace sentir ${emotion.name.toLowerCase()}?'
                        : '¿Qué te ayudaría a sentirte acompañado ahora?',
                    option,
                  ));
                  if (checkInQuestion == 0) {
                    checkInQuestion = 1;
                  } else {
                    checkInStage = 2;
                  }
                });
              }),
            ),
          TextButton(
            onPressed: () => setState(() => checkInStage = 2),
            child: const Text('Prefiero saltar estas preguntas'),
          ),
          if (checkInAnswer != null)
            Text(
              'Puedes cambiar de idea cuando quieras.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withValues(alpha: .5),
                fontSize: 11,
              ),
            ),
        ] else if (checkInStage == 2) ...[
          Center(child: EmotionPicture(emotion: emotion, size: 120)),
          Text(
            emotion.name,
            style: _display(26, color: emotion.color),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 10),
          _card(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Lo que sientes importa', style: _display(20)),
                const SizedBox(height: 8),
                Text(guide.$1, style: const TextStyle(color: Colors.white)),
                const SizedBox(height: 12),
                for (var i = 0; i < guide.$2.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text(
                      '${['○', '◇', '☆'][i]}  ${guide.$2[i]}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
              ],
            ),
          ),
          if (checkInEmotion == 2 || checkInEmotion == 5)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                '🌬️ Toma aire lentamente y suéltalo sin prisa.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFF81D4FA),
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          if (checkInEmotion == 3)
            const Padding(
              padding: EdgeInsets.all(12),
              child: Text(
                'Si no te sientes seguro, busca a un adulto de confianza.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFFE1BEE7)),
              ),
            ),
          const SizedBox(height: 12),
          _gradientButton(
            'Quiero expresarlo',
            () => setState(() => checkInStage = 3),
          ),
          TextButton(
            onPressed: () {
              controller.completeCheckIn(
                checkInEmotion,
                answers: checkInAnswers,
                notes: _emotionNotes.text,
                stickers: checkInStickers.toList(),
              );
              setState(() => checkInStage = 4);
            },
            child: const Text('Terminar por hoy'),
          ),
        ] else if (checkInStage == 3) ...[
          Text('Exprésalo a tu manera', style: _display(24)),
          const Text(
            'No tienes que escribir ni dibujar nada.',
            style: TextStyle(color: Colors.white),
          ),
          const SizedBox(height: 10),
          Container(
            height: 170,
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .94),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: checkInStickers.isEmpty
                  ? [
                      const Center(
                        child: Text(
                          'Tu espacio para dibujar o colocar emociones',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.black45),
                        ),
                      ),
                    ]
                  : checkInStickers
                        .map(
                          (index) => EmotionPicture(
                            emotion: emotions[index],
                            size: 42,
                          ),
                        )
                        .toList(),
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Pegatinas de emociones',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
          ),
          Wrap(
            spacing: 8,
            children: mainEmotions
                .map(
                  (index) => IconButton(
                    onPressed: () => setState(() => checkInStickers.add(index)),
                    icon: EmotionPicture(emotion: emotions[index], size: 28),
                  ),
                )
                .toList(),
          ),
          TextField(
            controller: _emotionNotes,
            maxLength: 180,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: '¿Quieres contar algo más? (opcional)',
              filled: true,
              fillColor: Colors.white.withValues(alpha: .07),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
          const SizedBox(height: 8),
          _gradientButton('Listo', () {
            controller.completeCheckIn(
              checkInEmotion,
              answers: checkInAnswers,
              notes: _emotionNotes.text,
              stickers: checkInStickers.toList(),
            );
            setState(() => checkInStage = 4);
          }),
        ] else ...[
          const SizedBox(height: 20),
          Center(child: EmotionPicture(emotion: emotion, size: 140)),
          Text(
            '¡Gracias por contarme cómo te sientes!',
            style: _display(25),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          const Text(
            'Todas las emociones son importantes. Puedes volver cuando quieras.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white),
          ),
          const SizedBox(height: 18),
          _gradientButton(
            'Volver al inicio',
            () => controller.selectTab('Inicio'),
          ),
          const SizedBox(height: 8),
          _settingsButton(
            'Elegir otro juego',
            Icons.sports_esports,
            () => controller.selectTab('Juegos'),
          ),
        ],
      ],
    );
  }

  Widget _settingsButton(String title, IconData icon, VoidCallback onTap) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: _card(
          InkWell(
            onTap: onTap,
            child: Row(
              children: [
                Icon(icon, color: const Color(0xFFCE93D8)),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
                const Icon(Icons.chevron_right, color: Colors.white),
              ],
            ),
          ),
        ),
      );
  Widget _switchRow(String title, bool initial) => _PreferenceSwitch(
    title: title,
    initial: initial,
    onChanged: (value) {
      controller.setPreference(title, value);
      if (title == 'Música') {
        unawaited(BackgroundMusicService.instance.setEnabled(value));
      }
      if (title == 'Sonido') TapSoundService.instance.setEnabled(value);
    },
  );
  Widget _quickAction(
    String icon,
    String title,
    VoidCallback onTap,
    Color color,
  ) => SizedBox(
    height: 66,
    child: Material(
      color: color.withValues(alpha: .15),
      borderRadius: BorderRadius.circular(19),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(19),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            border: Border.all(color: color.withValues(alpha: .45)),
            borderRadius: BorderRadius.circular(19),
          ),
          child: Row(
            children: [
              Text(icon, style: const TextStyle(fontSize: 24)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
  Widget _card(Widget child) => Container(
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .065),
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: _line),
    ),
    child: child,
  );
  Widget _pill(String text, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(
      color: color.withValues(alpha: .15),
      borderRadius: BorderRadius.circular(15),
      border: Border.all(color: color.withValues(alpha: .3)),
    ),
    child: Text(
      text,
      style: TextStyle(color: color, fontWeight: FontWeight.w900),
    ),
  );
  Widget _gradientButton(String text, VoidCallback onTap) => SizedBox(
    height: 52,
    child: DecoratedBox(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFD54F), Color(0xFFFFAB40)],
        ),
        borderRadius: BorderRadius.circular(17),
      ),
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          foregroundColor: _ink,
          padding: EdgeInsets.zero,
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          visualDensity: VisualDensity.compact,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(17),
          ),
        ),
        child: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          softWrap: false,
          textAlign: TextAlign.center,
          style: const TextStyle(fontWeight: FontWeight.w900),
        ),
      ),
    ),
  );
}

class _PreferenceSwitch extends StatefulWidget {
  const _PreferenceSwitch({
    required this.title,
    required this.initial,
    required this.onChanged,
  });
  final String title;
  final bool initial;
  final ValueChanged<bool> onChanged;
  @override
  State<_PreferenceSwitch> createState() => _PreferenceSwitchState();
}

class _PreferenceSwitchState extends State<_PreferenceSwitch> {
  late bool value = widget.initial;
  @override
  Widget build(BuildContext context) => SwitchListTile(
    title: Text(
      widget.title,
      style: const TextStyle(fontWeight: FontWeight.w700),
    ),
    activeThumbColor: _gold,
    value: value,
    onChanged: (next) {
      setState(() => value = next);
      widget.onChanged(next);
    },
  );
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.game,
    required this.onStars,
    required this.onSettings,
  });
  final GameState game;
  final VoidCallback onStars;
  final VoidCallback onSettings;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 7, 16, 5),
    child: Row(
      children: [
        Semantics(
          button: true,
          label: 'Tus estrellas. Abrir colección.',
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(15),
            child: InkWell(
              onTap: onStars,
              borderRadius: BorderRadius.circular(15),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: _gold.withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: _gold.withValues(alpha: .25)),
                ),
                child: Row(
                  children: [
                    const Text(
                      '★ ',
                      style: TextStyle(color: _gold, fontSize: 18),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'ESTRELLAS DISPONIBLES',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 8,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        Text(
                          '${game.starBalance}',
                          style: _display(18, color: _gold),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const Spacer(),
        IconButton(
          tooltip: 'Ajustes',
          onPressed: onSettings,
          icon: const Icon(Icons.settings_outlined, color: Colors.white),
        ),
      ],
    ),
  );
}

class _BottomNav extends StatelessWidget {
  const _BottomNav({
    required this.active,
    required this.onSelect,
    required this.onSos,
    required this.onEmotions,
    required this.showSos,
  });
  final String active;
  final ValueChanged<String> onSelect;
  final VoidCallback onSos;
  final VoidCallback onEmotions;
  final bool showSos;

  @override
  Widget build(BuildContext context) {
    const collection = 'Colecci\u00f3n';
    final labels = const ['Inicio', 'Juegos', '', collection, 'Perfil'];
    final selectedIndex = labels.indexOf(active).clamp(0, labels.length - 1);
    return NavigationBar(
      backgroundColor: const Color(0xFF100D38),
      indicatorColor: const Color(0xFF514391),
      selectedIndex: selectedIndex,
      onDestinationSelected: (index) {
        if (index == 2) {
          if (showSos) {
            onSos();
          } else {
            onEmotions();
          }
        } else {
          onSelect(labels[index]);
        }
      },
      destinations: [
        const NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home),
          label: 'Inicio',
        ),
        const NavigationDestination(
          icon: Icon(Icons.sports_esports_outlined),
          selectedIcon: Icon(Icons.sports_esports),
          label: 'Juegos',
        ),
        showSos
            ? const NavigationDestination(
                icon: _SosNavIcon(selected: false),
                selectedIcon: _SosNavIcon(selected: true),
                label: '',
              )
            : const NavigationDestination(
                icon: _EmotionNavIcon(),
                selectedIcon: _EmotionNavIcon(),
                label: '',
              ),
        const NavigationDestination(
          icon: Icon(Icons.auto_awesome_outlined),
          selectedIcon: Icon(Icons.auto_awesome),
          label: collection,
        ),
        const NavigationDestination(
          icon: Icon(Icons.person_outline),
          selectedIcon: Icon(Icons.person),
          label: 'Perfil',
        ),
      ],
    );
  }
}

class _EmotionNavIcon extends StatelessWidget {
  const _EmotionNavIcon();

  @override
  Widget build(BuildContext context) => Transform.translate(
    offset: const Offset(0, 9),
    child: Container(
      width: 54,
      height: 54,
      decoration: BoxDecoration(
        color: const Color(0xFF7755C7),
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFC7B7FF), width: 1.5),
        boxShadow: const [
          BoxShadow(color: Color(0x667755C7), blurRadius: 8, spreadRadius: 1),
        ],
      ),
      child: const Icon(Icons.emoji_emotions, size: 29, color: Colors.white),
    ),
  );
}

/// Menú que se despliega al pulsar SOS: expresarse o hablar con el profesor.
class _SosMenu extends StatelessWidget {
  const _SosMenu({
    required this.onClose,
    required this.onExpress,
    required this.onTeacher,
  });

  final VoidCallback onClose;
  final VoidCallback onExpress;
  final VoidCallback onTeacher;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      // Fondo oscuro: tocar fuera cierra el menú.
      Positioned.fill(
        child: GestureDetector(
          onTap: onClose,
          child: ColoredBox(color: Colors.black.withValues(alpha: .45)),
        ),
      ),
      Align(
        alignment: Alignment.bottomCenter,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 1, end: 0),
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          builder: (context, t, child) => Transform.translate(
            offset: Offset(0, 80 * t),
            child: Opacity(opacity: 1 - t, child: child),
          ),
          child: Container(
            width: double.infinity,
            margin: const EdgeInsets.fromLTRB(10, 0, 10, 8),
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
            decoration: BoxDecoration(
              color: const Color(0xFF1E1A4A),
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: const Color(0xFF3D3875)),
              boxShadow: const [
                BoxShadow(color: Color(0x88000000), blurRadius: 24),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Estoy aquí para ayudarte',
                        style: _display(24),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Cerrar',
                      onPressed: onClose,
                      icon: const Icon(Icons.close, color: Colors.white70),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                const Text(
                  'Elige lo que necesitas. Puedes cerrar este menú cuando quieras.',
                  style: TextStyle(
                    color: Colors.white60,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 16),
                _SosMenuOption(
                  title: 'Quiero expresar lo que me pasa',
                  subtitle:
                      'Elige una emoción y encuentra una opción de apoyo.',
                  color: const Color(0xFF2A3672),
                  border: const Color(0xFF4A5AA8),
                  onTap: onExpress,
                ),
                const SizedBox(height: 12),
                _SosMenuOption(
                  title: 'Quiero hablar con mi profesor/a',
                  subtitle: 'Prepara un mensaje privado y revísalo antes de continuar.',
                  color: const Color(0xFF3F2453),
                  border: const Color(0xFF7A3F6E),
                  onTap: onTeacher,
                ),
              ],
            ),
          ),
        ),
      ),
    ],
  );
}

class _SosMenuOption extends StatelessWidget {
  const _SosMenuOption({
    required this.title,
    required this.subtitle,
    required this.color,
    required this.border,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final Color color;
  final Color border;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Ink(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              style: const TextStyle(
                color: Colors.white60,
                fontSize: 13,
                height: 1.35,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _SosNavIcon extends StatelessWidget {
  const _SosNavIcon({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) => Transform.translate(
    offset: const Offset(0, 9),
    child: Container(
      width: 54,
      height: 54,
      decoration: BoxDecoration(
        color: const Color(0xFFE53945),
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? Colors.white : const Color(0xFFFF9A9F),
          width: selected ? 2 : 1,
        ),
        boxShadow: const [
          BoxShadow(color: Color(0x66E53945), blurRadius: 8, spreadRadius: 1),
        ],
      ),
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.favorite, size: 21, color: Colors.white),
          Text(
            'SOS',
            style: TextStyle(
              color: Colors.white,
              fontSize: 11,
              height: 1,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    ),
  );
}

String emotionCheckInSentence(Emotion emotion) =>
    'Hoy sientes ${emotion.name.toLowerCase()}.';

void _showEmotionLearning(BuildContext context, Emotion emotion) {
  const body = [
    'Puedes sonreír, notar energía y tener ganas de compartir.',
    'Quizá tengas menos energía, ganas de llorar o de estar tranquilo.',
    'Puedes notar calor, tensión o ganas de protestar.',
    'El corazón puede latir rápido y quizá quieras buscar protección.',
    'Quizá arrugues la nariz o quieras apartarte de algo.',
    'Puedes notar mariposas en la tripa o muchos pensamientos a la vez.',
    'Quizá pienses mucho en algo que otra persona tiene.',
    'Puedes ponerte colorado o querer esconderte un poco.',
    'Quizá te cueste concentrarte y quieras hacer otra cosa.',
  ];
  const situations = [
    'Al jugar, aprender algo nuevo o compartir un buen momento.',
    'Al echar de menos a alguien o cuando algo no sale como querías.',
    'Cuando algo parece injusto o alguien no respeta tus límites.',
    'Ante algo desconocido o cuando crees que podrías estar en peligro.',
    'Al probar un sabor, oler algo o tocar algo que no te gusta.',
    'Antes de una prueba, una actuación o un cambio importante.',
    'Cuando otra persona tiene algo que también te gustaría tener.',
    'Al equivocarte delante de otras personas o conocer gente nueva.',
    'Mientras esperas o cuando una actividad deja de interesarte.',
  ];
  final index = emotions.indexOf(emotion).clamp(0, emotions.length - 1);
  showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Row(
        children: [
          EmotionPicture(emotion: emotion, size: 42),
          const SizedBox(width: 10),
          Expanded(child: Text(emotion.name)),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            _emotionSection('¿Qué significa?', emotion.description),
            _emotionSection('¿Cómo puedes sentirte?', body[index]),
            _emotionSection('¿Cuándo puede aparecer?', situations[index]),
            _emotionSection('Un ejemplo', emotion.example),
            _emotionSection(
              'Recuerda',
              '${emotion.tip} Todas las emociones son válidas.',
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cerrar'),
        ),
      ],
    ),
  );
}

Widget _emotionSection(String title, String text) => Padding(
  padding: const EdgeInsets.only(bottom: 12),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      const SizedBox(height: 3),
      Text(text),
    ],
  ),
);

String _mascotTitle(int level, String grade) {
  const lowerTitles = [
    'Guardián',
    'Explorador',
    'Aventurero',
    'Amigo fiel',
    'Valiente',
    'Superestrella',
    'Gran explorador',
    'Héroe del bosque',
    'Campeón',
    'Leyenda mágica',
  ];
  const upperTitles = [
    'Aprendiz de calma',
    'Observador',
    'Explorador emocional',
    'Guardián de emociones',
    'Maestro de la pausa',
    'Consejero amable',
    'Corazón sereno',
    'Guía del bienestar',
    'Maestro del equilibrio',
    'Maestro Zen',
  ];
  final titles = grade == 'lower' ? lowerTitles : upperTitles;
  return titles[level.clamp(1, 10) - 1];
}

Widget _mascotTitleBadge(int level, String grade) => Container(
  padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
  decoration: BoxDecoration(
    color: const Color(0xFF4A3D83),
    borderRadius: BorderRadius.circular(20),
    border: Border.all(color: const Color(0xFFB7A6FF).withValues(alpha: .55)),
  ),
  child: Text(
    _mascotTitle(level, grade),
    textAlign: TextAlign.center,
    style: const TextStyle(
      color: Color(0xFFE5DFFF),
      fontSize: 11,
      fontWeight: FontWeight.w900,
    ),
  ),
);

int _requiredPetLevel(String id) => switch (id) {
  'cap' => 2,
  'collar' || 'bg-sunset' => 3,
  'wizardHat' || 'glasses' => 4,
  'rainbowCollar' || 'roundGlasses' => 5,
  'firefighterHat' || 'bg-forest' => 6,
  'rainbowWatch' || 'spaceStickers' => 7,
  'pirateHat' || 'bg-underwater' => 8,
  'crown' || 'bg-space' => 9,
  'chain67' || 'bg-candy' => 10,
  _ => 1,
};

String _levelRewardAccessoryName(int level) => switch (level) {
  2 => 'Gorra',
  3 => 'Lazo',
  4 => 'Sombrero de mago',
  5 => 'Collar arcoíris',
  6 => 'Casco de bombero',
  7 => 'Reloj arcoíris',
  8 => 'Sombrero pirata',
  9 => 'Corona',
  10 => 'Mundo de dulces',
  _ => 'una sorpresa',
};

List<String> _mascotMessages(int level, String grade) {
  const lowerMessages = [
    '¡Qué alegría jugar contigo!',
    'Un paso pequeño también te acerca a lo que quieres.',
    'Si algo te preocupa, cuéntaselo a alguien de confianza.',
    'Respiremos juntos: entra aire por la nariz y suéltalo despacito.',
    'Estar enfadado está bien; puedes hacer una pausa antes de actuar.',
    '¿Probamos a contar despacio hasta cinco?',
    'Cuando algo cuesta, pedir ayuda también es de valientes.',
    'Puedes cambiar de idea cuando aprendes algo nuevo.',
    'Tu cuerpo también te avisa: escucha cómo te sientes.',
    'Hoy hiciste lo mejor que pudiste, y eso vale.',
  ];
  const upperMessages = [
    'Me alegra compartir este momento contigo.',
    'Una pausa breve puede ayudarte a elegir el siguiente paso.',
    'No tienes que resolverlo todo de una vez.',
    'Ponerle nombre a una emoción puede hacerla más manejable.',
    'Prueba a inhalar lento y soltar el aire todavía más lento.',
    'Pedir apoyo también es una forma de cuidarte.',
    '¿Qué te diría a ti una persona que te quiere?',
    'Puedes sentir dos emociones distintas a la vez.',
    'Un límite respetuoso también protege tu bienestar.',
    'Puedes volver a intentarlo cuando estés preparado.',
  ];
  final messages = grade == 'lower' ? lowerMessages : upperMessages;
  return messages.take(level.clamp(1, 10).toInt()).toList();
}

enum _DogReaction { wave, jump, spin }

class _InteractiveMascot extends StatefulWidget {
  const _InteractiveMascot({
    required this.petIndex,
    required this.level,
    required this.grade,
    required this.onReaction,
    required this.child,
  });

  final int petIndex;
  final int level;
  final String grade;
  final VoidCallback onReaction;
  final Widget child;

  @override
  State<_InteractiveMascot> createState() => _InteractiveMascotState();
}

class _InteractiveMascotState extends State<_InteractiveMascot> {
  Timer? _messageTimer;
  final math.Random _random = math.Random();
  int _reaction = 0;
  _DogReaction? _dogReaction;
  String? _message;
  bool _pressed = false;

  bool get _isDog =>
      availablePets[widget.petIndex.clamp(0, availablePets.length - 1)].name ==
      'Perro';

  @override
  void dispose() {
    _messageTimer?.cancel();
    super.dispose();
  }

  void _react() {
    final messages = _mascotMessages(widget.level, widget.grade);
    final nextMessage = messages[_reaction % messages.length];
    final dogReaction = _isDog
        ? _DogReaction.values[_random.nextInt(_DogReaction.values.length)]
        : null;
    widget.onReaction();
    setState(() {
      _reaction++;
      _dogReaction = dogReaction;
      _message = nextMessage;
    });
    _messageTimer?.cancel();
    _messageTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) setState(() => _message = null);
    });
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTapDown: (_) => setState(() => _pressed = true),
    onTapUp: (_) => setState(() => _pressed = false),
    onTapCancel: () => setState(() => _pressed = false),
    onTap: _react,
    child: AnimatedScale(
      scale: _pressed ? .96 : 1,
      duration: const Duration(milliseconds: 110),
      curve: Curves.easeOutCubic,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          TweenAnimationBuilder<double>(
            key: ValueKey(_reaction),
            tween: Tween(begin: _reaction == 0 ? 1 : 0, end: 1),
            duration: Duration(milliseconds: _isDog ? 760 : 480),
            curve: _isDog && _dogReaction == _DogReaction.spin
                ? Curves.easeInOutCubic
                : Curves.easeOutCubic,
            builder: (context, progress, child) {
              final mascot = child!;
              if (!_isDog) {
                final scale = .9 + .1 * progress;
                return Transform.scale(scale: scale, child: mascot);
              }

              final dog = switch (_dogReaction) {
                _DogReaction.wave => Transform.rotate(
                  angle: math.sin(progress * math.pi * 2) * .055,
                  child: mascot,
                ),
                _DogReaction.jump => Transform.translate(
                  offset: Offset(0, -math.sin(progress * math.pi) * 18),
                  child: Transform.scale(
                    scale: 1 + math.sin(progress * math.pi) * .035,
                    child: mascot,
                  ),
                ),
                _DogReaction.spin => Transform.rotate(
                  angle: math.pi * 2 * progress,
                  child: mascot,
                ),
                null => mascot,
              };
              return Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  dog,
                  if (_dogReaction == _DogReaction.wave)
                    Positioned(
                      top: -12,
                      right: -6,
                      child: Transform.rotate(
                        angle: math.sin(progress * math.pi * 2) * .42,
                        child: const Text('👋', style: TextStyle(fontSize: 34)),
                      ),
                    ),
                ],
              );
            },
            child: widget.child,
          ),
          if (_message case final message?)
            Positioned(
              top: -34,
              left: -12,
              right: -12,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: ScaleTransition(
                    scale: Tween<double>(begin: .92, end: 1).animate(animation),
                    child: child,
                  ),
                ),
                child: Material(
                  key: ValueKey(message),
                  color: const Color(0xFF211957),
                  elevation: 5,
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFB7A6FF)),
                    ),
                    child: Text(
                      message,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

class _Mascot extends StatelessWidget {
  const _Mascot({
    required this.index,
    this.mood = 'neutral',
    this.size = 100,
    this.level = 1,
    this.equipped = const <String>{},
  });
  final int index;
  final String mood;
  final double size;
  final int level;
  final Set<String> equipped;

  @override
  Widget build(BuildContext context) {
    final pet = availablePets[index.clamp(0, availablePets.length - 1)];
    final petScale = .85 + ((level.clamp(1, 10) - 1) / 9) * .3;
    final displaySize = size * petScale;
    final auraColor = level >= 10
        ? const Color(0xFFFFD54F)
        : level >= 5
        ? const Color(0xFFE0E0E0)
        : null;
    // Un accesorio por hueco; se dibujan de atrás hacia delante.
    final accessoryForSlot = <String, String>{};
    for (final id in equipped.where((id) => _requiredPetLevel(id) <= level)) {
      final slot = accessorySlotFor(id);
      if (accessoryLayerOrder.contains(slot)) {
        accessoryForSlot.putIfAbsent(slot, () => id);
      }
    }

    return AnimatedContainer(
      width: displaySize,
      height: displaySize,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutBack,
      child: Stack(
        clipBehavior: Clip.none,
        alignment:
            Alignment.center, // <-- IMPORTANTE: Alineamos el Stack al centro
        children: [
          if (auraColor case final color?)
            Container(
              width: displaySize * .8,
              height: displaySize * .8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: color.withValues(alpha: .72),
                    blurRadius: displaySize * .24,
                    spreadRadius: displaySize * .035,
                  ),
                ],
              ),
            ),
          Positioned.fill(
            child: PetMoodPicture(pet: pet, mood: mood, size: displaySize),
          ),
          // Las imágenes "puestas" comparten el marco de la mascota (512x584),
          // así que encajan superponiéndolas con el mismo ajuste.
          for (final slot in accessoryLayerOrder)
            if (accessoryForSlot[slot] case final id?)
              if (accessoryWornAsset(id) case final asset?)
                Positioned.fill(
                  child: IgnorePointer(
                    child: Image.asset(
                      asset,
                      fit: BoxFit.contain,
                      semanticLabel: _accessoryName(id),
                      errorBuilder: (context, error, stackTrace) =>
                          const SizedBox.shrink(),
                    ),
                  ),
                ),
        ],
      ),
    );
  }
}

/// Icono de la tienda; si falta la imagen se muestra el emoji.
Widget _accessoryIcon(String id, String fallback, double size) {
  final asset = accessoryIconAsset(id);
  final emoji = Text(fallback, style: TextStyle(fontSize: size * .6));
  if (asset == null) return emoji;
  return Image.asset(
    asset,
    width: size,
    height: size,
    fit: BoxFit.contain,
    semanticLabel: _accessoryName(id),
    errorBuilder: (context, error, stackTrace) => emoji,
  );
}

TextStyle _display(double size, {Color color = Colors.white}) => TextStyle(
  fontFamily: 'Fredoka',
  fontSize: size,
  color: color,
  fontWeight: FontWeight.w900,
  height: 1.15,
  letterSpacing: -.4,
);
TextStyle get _eyebrow => const TextStyle(
  fontSize: 9,
  fontWeight: FontWeight.w900,
  letterSpacing: 1.2,
  color: Color(0xFFB7C6FF),
);
String _accessoryName(String id) => switch (id) {
  'cap' => 'Gorra',
  'crown' => 'Corona',
  'firefighterHat' => 'Casco de bombero',
  'pirateHat' => 'Sombrero pirata',
  'wizardHat' => 'Sombrero de mago',
  'collar' => 'Lazo',
  'rainbowCollar' => 'Collar arcoíris',
  'cubanChain' => 'Cadena cubana',
  'pearlCollar' => 'Collar de perlas',
  'chain67' => 'Cadena 67',
  'watch' => 'Reloj',
  'digitalWatch' => 'Reloj digital',
  'sportWatch' => 'Reloj deportivo',
  'rainbowWatch' => 'Reloj arcoíris',
  'shirt' => 'Camiseta',
  'firefighterSuit' => 'Traje de bombero',
  'pirateCoat' => 'Abrigo pirata',
  'hoodie' => 'Sudadera',
  'pajamas' => 'Pijama',
  'stickers' => 'Pegatinas brillantes',
  'sticker67' => 'Pegatina 67',
  'spaceStickers' => 'Pegatinas espaciales',
  'flowerStickers' => 'Pegatinas de flores',
  'glasses' => 'Gafas',
  'sunglasses' => 'Gafas de sol',
  'roundGlasses' => 'Gafas redondas',
  'heartGlasses' => 'Gafas de corazón',
  'starGlasses' => 'Gafas de estrella',
  'goggles' => 'Gafas de bucear',
  'santaHat' => 'Gorro navideño',
  'antlers' => 'Cuernos de reno',
  'christmasScarf' => 'Bufanda navideña',
  'christmasJumper' => 'Jersey navideño',
  'snowStickers' => 'Pegatinas de nieve',
  'bg-meadow' => 'Pradera',
  'bg-sunset' => 'Atardecer',
  'bg-city' => 'Ciudad',
  'bg-forest' => 'Bosque',
  'bg-beach' => 'Playa',
  'bg-mountains' => 'Montañas',
  'bg-garden' => 'Jardín',
  'bg-snow' => 'Nieve',
  'bg-underwater' => 'Fondo submarino',
  'bg-space' => 'Espacio',
  'bg-volcano' => 'Volcán',
  'bg-candy' => 'Mundo de dulces',
  _ => id,
};

LinearGradient _landscapeGradient(String? id) => switch (id) {
  'bg-sunset' => const LinearGradient(
    colors: [Color(0xFF6A5ACD), Color(0xFFFF8A65), Color(0xFFFFD180)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  ),
  'bg-city' => const LinearGradient(
    colors: [Color(0xFF81D4FA), Color(0xFF7986CB)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  ),
  'bg-forest' => const LinearGradient(
    colors: [Color(0xFF355C7D), Color(0xFF2E7D5B), Color(0xFF174B3B)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  ),
  'bg-beach' => const LinearGradient(
    colors: [Color(0xFF81D4FA), Color(0xFF29B6F6), Color(0xFFFFE082)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  ),
  'bg-mountains' => const LinearGradient(
    colors: [Color(0xFF90CAF9), Color(0xFF78909C), Color(0xFF46665A)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  ),
  'bg-garden' => const LinearGradient(
    colors: [Color(0xFFB3E5FC), Color(0xFF81C784)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  ),
  'bg-snow' => const LinearGradient(
    colors: [Color(0xFFB3E5FC), Color(0xFFE8EAF6), Colors.white],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  ),
  'bg-underwater' => const LinearGradient(
    colors: [Color(0xFF26C6DA), Color(0xFF0277BD), Color(0xFF004D73)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  ),
  'bg-space' => const LinearGradient(
    colors: [Color(0xFF090B2F), Color(0xFF311B92), Color(0xFF0D103E)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  ),
  'bg-volcano' => const LinearGradient(
    colors: [Color(0xFF45275B), Color(0xFFEF6C4D), Color(0xFF512D38)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  ),
  'bg-candy' => const LinearGradient(
    colors: [Color(0xFFF8BBD0), Color(0xFFCE93D8), Color(0xFF81D4FA)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  ),
  _ => const LinearGradient(
    colors: [Color(0xFF80D8FF), Color(0xFF7ED46B)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  ),
};

Color _gameColor(String id) => switch (id) {
  'train' => const Color(0xFF4DD0E1),
  'roulette' || 'tictactoe' => _gold,
  'mirror' || 'detective' => const Color(0xFFCE93D8),
  'semaforo' => const Color(0xFFEF5350),
  'lab' || 'music' => const Color(0xFF81D4FA),
  'proverbs' => const Color(0xFFF48FB1),
  _ => const Color(0xFF4DD0E1),
};
