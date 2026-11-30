import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../../core/models/emotion.dart';
import '../../core/models/game_result_data.dart';
import '../../core/models/pet.dart';
import '../../core/models/proverb_question.dart';
import '../../core/models/question_bank_item.dart';
import '../../shared/widgets/emotion_picture.dart';
import '../../shared/widgets/pet_mood_picture.dart';
import 'breathing_exercise.dart';
import 'emotion_question.dart';
import 'game_difficulty.dart';
import 'exercise_animation.dart';
import 'train_widgets.dart';
import 'emotion_question_bank.dart';
import 'proverb_question_bank.dart';
import '../home/home_controller.dart';
import '../../core/services/background_music_service.dart';
import '../../core/services/supabase_session_service.dart';
import '../../core/services/teacher_sos_message_service.dart';
import '../../core/ui/unicode_code_point_length_formatter.dart';

import 'package:audioplayers/audioplayers.dart';

class GameView extends StatefulWidget {
  const GameView({
    super.key,
    required this.id,
    required this.controller,
    this.teacherSosGateway,
  });
  final String id;
  final HomeController controller;
  final TeacherSosMessageGateway? teacherSosGateway;
  @override
  State<GameView> createState() => _GameViewState();
}

class _GameViewState extends State<GameView>
    with SingleTickerProviderStateMixin {
  final AudioPlayer _audioPlayer = AudioPlayer();
  List<EmotionQuestion> _sessionQuestions = [];
  List<EmotionQuestion> _ticTacToeQuestions = [];
  List<QuestionBankItem> _bankQuestions = [];
  List<QuestionBankItem> _challengeQuestions = [];
  List<ProverbQuestion> _proverbQuestions = [];
  bool _questionsLoading = true;
  String? _questionLoadError;
  final _random = Random();
  final Map<String, List<int>> _optionOrders = {};
  GameDifficulty get _difficulty =>
      GameDifficulty(widget.controller.game.grade);

  List<T> _quizOptions<T>(String key, List<T> options, T answer) {
    final incorrect = options.where((option) => option != answer).toList();
    return _orderedOptions(key, [
      answer,
      ...incorrect.take(_difficulty.answerChoices - 1),
    ]);
  }

  List<T> _orderedOptions<T>(String key, List<T> options) {
    final order = _optionOrders.putIfAbsent(
      key,
      () => List.generate(options.length, (i) => i)..shuffle(_random),
    );
    return [for (final index in order) options[index]];
  }

  int step = 0;
  int? selected;
  bool proverbSolved = false;
  final List<String> board = List.filled(9, '');
  String? ticTacToeResult;
  bool ticTacToeResultRecorded = false;
  bool? ticTacToeEmotionAnswer;
  bool ticTacToeRewarded = false;
  EmotionQuestion? ticTacToeQuestion;
  int ticTacToeEmotionIndex = 0;

  /// null = elegir modo, 'app' = contra la app, 'friend' = dos jugadores.
  String? ticTacToeMode;
  int ticTacToePlayer2EmotionIndex = 1;

  /// Modo dos jugadores: 1 = elige Jugador 1, 2 = elige Jugador 2, 3 = jugando.
  int ticTacToeSetupStep = 1;
  String ticTacToeTurn = 'X';
  String ticTacToeDifficulty = 'normal';
  final Set<int> revealed = {};
  final Set<int> matched = {};
  bool busy = false;
  int? rouletteEmotion;
  bool rouletteFinished = false;
  bool rouletteSuccess = false;
  bool rouletteAllCorrect = true;
  int rouletteCorrect = 0;
  bool? rouletteAnswerCorrect;
  late final AnimationController _rouletteController;
  double _rouletteTargetAngle = 0;
  bool rouletteSpinning = false;
  bool _rouletteLanding = false;
  String trainPhase = 'intro';
  late List<int> trainOrder = List.generate(emotions.length, (index) => index)
    ..shuffle();
  int trainCountdown = 5;
  int trainRound = 1;
  int? trainTarget;
  int? trainSelected;
  int trainCorrect = 0;
  int quizCorrect = 0;
  Timer? trainTimer;
  int musicTrack = 0;
  bool musicPlaying = false;
  int sosStage = 0;
  String? sosContext;
  String? sosSupport;
  final Set<int> sosEmotions = {};
  final TextEditingController _teacherMessage = TextEditingController(
    text:
        'Hola, necesito hablar contigo porque hay algo que me preocupa. '
        '¿Podemos hablar cuando puedas?',
  );
  bool teacherMessageConfirmed = false;
  bool _teacherMessageSending = false;
  bool _teacherMessageDeliveryUnknown = false;
  String? _teacherMessageRequestId;
  String? _teacherMessageError;

  @override
  void initState() {
    super.initState();
    _rouletteController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 5200),
    );
    _refreshQuestionSet();
  }

  @override
  void didUpdateWidget(covariant GameView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.id != widget.id) _refreshQuestionSet();
  }

  void _refreshQuestionSet() {
    final requestedId = widget.id;
    if (mounted) setState(() => _questionsLoading = true);
    quizCorrect = 0;
    _optionOrders.clear();
    unawaited(() async {
      try {
        List<QuestionBankItem> questions = [];
        List<EmotionQuestion> ticTacToeQuestions = [];
        List<QuestionBankItem> challengeQuestions = [];
        List<ProverbQuestion> proverbQuestions = [];
        if (requestedId == 'challenge') {
          final challengeEmotion = widget.controller.challengeEmotion.clamp(
            0,
            emotions.length - 1,
          );
          challengeQuestions =
              await widget.controller.loadGameQuestions(
                  'challenge',
                  schoolStage: widget.controller.game.grade,
                  emotion: emotions[challengeEmotion].name,
                )
                ..shuffle(_random);
        } else if (requestedId == 'tictactoe') {
          final banks = await Future.wait([
            widget.controller.loadGameQuestions('mirror'),
            widget.controller.loadGameQuestions('detective'),
          ]);
          ticTacToeQuestions = [
            ...banks.expand((bank) => bank).map(emotionQuestionFromBankItem),
          ];
        } else if (requestedId == 'proverbs') {
          proverbQuestions = selectRandomProverbs(
            await widget.controller.loadProverbs(
              schoolStage: widget.controller.game.grade,
            ),
            count: _difficulty.proverbQuestions,
            random: _random,
          );
        } else if (const {
          'mirror',
          'detective',
          'roulette',
          'train',
        }.contains(requestedId)) {
          questions = await widget.controller.loadGameQuestions(requestedId);
        }
        if (!mounted || widget.id != requestedId) return;
        final sessionQuestions =
            const {'mirror', 'detective'}.contains(requestedId)
            ? randomQuestionSet(
                questions,
                count: _difficulty.quizQuestions,
                random: _random,
              )
            : <EmotionQuestion>[];
        final hasQuestions = switch (requestedId) {
          'challenge' =>
            challengeQuestions.length >= _difficulty.challengeQuestions,
          'mirror' ||
          'detective' => sessionQuestions.length == _difficulty.quizQuestions,
          'proverbs' => proverbQuestions.length == _difficulty.proverbQuestions,
          'roulette' || 'train' => questions.length >= 3,
          'tictactoe' => ticTacToeQuestions.isNotEmpty,
          _ => true,
        };
        setState(() {
          _bankQuestions = questions;
          _sessionQuestions = sessionQuestions;
          _ticTacToeQuestions = ticTacToeQuestions;
          _challengeQuestions = challengeQuestions
              .take(_difficulty.challengeQuestions)
              .toList();
          _proverbQuestions = proverbQuestions;
          _questionLoadError = hasQuestions
              ? null
              : 'No se pudieron cargar las preguntas. Inténtalo de nuevo.';
          _questionsLoading = false;
        });
      } catch (_) {
        if (!mounted || widget.id != requestedId) return;
        setState(() {
          _questionLoadError =
              'No se pudieron cargar las preguntas. Inténtalo de nuevo.';
          _questionsLoading = false;
        });
      }
    }());
  }

  @override
  void dispose() {
    trainTimer?.cancel();
    _rouletteController.dispose();
    _teacherMessage.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  void _exitActivity() {
    _audioPlayer.stop();
    BackgroundMusicService.instance.resumeAfterOtherAudio();
    if (widget.id == 'music' && musicPlaying) {
      musicPlaying = false;
      _finish(reward: 2, xp: 10);
    } else {
      widget.controller.back();
    }
  }

  static const _titles = <String, String>{
    'mirror': 'Espejo de expresiones',
    'semaforo': 'Semáforo de calma',
    'detective': 'Detective de emociones',
    'lab': 'Laboratorio de respiración',
    'movement': '¡Muévete como yo!',
    'proverbs': 'El refranero divertido',
    'challenge': 'Reto emocional',
    'tictactoe': 'Tres en raya',
    'train': 'El tren de las emociones',
    'music': 'Música para ti',
    'roulette': 'Ruleta de emociones',
    'sos': 'Estoy aquí contigo',
    'sos-teacher': 'Mensaje para tu profesor/a',
  };
  static const _icons = <String, String>{
    'mirror': '🪞',
    'semaforo': '🚦',
    'detective': '🕵️',
    'lab': '🌬️',
    'movement': '🤸',
    'proverbs': '📖',
    'challenge': '💡',
    'tictactoe': '⭕',
    'train': '🚂',
    'music': '🎵',
    'roulette': '✨',
    'sos': '💜',
    'sos-teacher': '💌',
  };
  @override
  Widget build(BuildContext context) {
    final title = _titles[widget.id] ?? 'Actividad';
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 2, 16, 10),
          child: Row(
            children: [
              IconButton(
                onPressed: _exitActivity,
                icon: const Icon(Icons.arrow_back),
              ),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              Text(
                '⭐ ${widget.controller.game.starBalance}',
                style: const TextStyle(
                  color: Color(0xFFFFD54F),
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
                children: [_body()],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _body() {
    const questionDrivenGames = {
      'mirror',
      'detective',
      'challenge',
      'proverbs',
      'roulette',
      'train',
      'tictactoe',
    };
    if (questionDrivenGames.contains(widget.id)) {
      if (_questionsLoading) {
        return const Center(child: CircularProgressIndicator());
      }
      if (_questionLoadError != null) return _questionBankUnavailable();
    }
    if (widget.id == 'sos') return _sos();
    if (widget.id == 'sos-teacher') return _teacherMessageView();
    if (widget.id == 'tictactoe') return _ticTacToe();
    if (widget.id == 'train') return _memory();
    if (widget.id == 'lab') return _breathing();
    if (widget.id == 'semaforo') return _trafficLight();
    if (widget.id == 'movement') return _movement();
    if (widget.id == 'proverbs') return _proverbs();
    if (widget.id == 'music') return _music();
    if (widget.id == 'roulette') return _roulette();
    if (widget.id == 'challenge' ||
        const {'mirror', 'detective'}.contains(widget.id)) {
      return _quiz();
    }
    return _intro();
  }

  Widget _questionBankUnavailable() => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      const Text(
        'No se han podido cargar las preguntas.',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 12),
      _button('Reintentar', _refreshQuestionSet),
    ],
  );

  String get _today {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  Widget _roulette() {
    final game = widget.controller.game;
    if (!rouletteFinished && game.rouletteDate == _today) {
      return Column(
        children: [
          const SizedBox(height: 28),
          const Text('🌙', style: TextStyle(fontSize: 72)),
          const Text(
            'La ruleta está descansando',
            style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          const Text(
            'Ya has usado tu oportunidad de hoy. ¡Vuelve mañana!',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 18),
          _button('Volver a juegos', widget.controller.back),
        ],
      );
    }
    if (rouletteFinished) {
      final emotion = emotions[rouletteEmotion ?? 0];
      return Column(
        children: [
          const SizedBox(height: 20),
          Text(
            rouletteSuccess ? '✨  ⭐  ✨' : '💜',
            style: const TextStyle(fontSize: 44),
          ),
          if (rouletteSuccess) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: emotion.color.withValues(alpha: .16),
                shape: BoxShape.circle,
                border: Border.all(color: emotion.color, width: 3),
              ),
              child: EmotionPicture(emotion: emotion, size: 144),
            ),
            const SizedBox(height: 16),
          ],
          Text(
            rouletteSuccess
                ? '¡${emotion.name} desbloqueada!'
                : 'Hoy hemos aprendido juntos',
            style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w900),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 10),
          Text(
            rouletteSuccess
                ? 'Has respondido las tres preguntas correctamente. ¡Ganaste 4 estrellas!'
                : 'No pasa nada: cada intento enseña algo. Puedes probar otra vez mañana.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 18),
          _button('Volver a juegos', widget.controller.back),
        ],
      );
    }
    if (rouletteEmotion == null || rouletteSpinning) {
      return _rouletteWheelScreen();
    }
    final emotion = emotions[rouletteEmotion!];
    final question = _bankQuestions[step.clamp(0, _bankQuestions.length - 1)];
    final correctAnswer = step == 0
        ? question.correctAnswer.replaceFirst(
            'alegría',
            emotion.name.toLowerCase(),
          )
        : question.correctAnswer;
    final baseOptions = [correctAnswer, ...question.incorrectAnswers];
    final options = _orderedOptions('roulette-$step', baseOptions);
    final correctIndex = options.indexOf(correctAnswer);
    return Column(
      children: [
        Row(
          children: [
            EmotionPicture(emotion: emotion, size: 72),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'PREGUNTA ${step + 1} DE 3',
                    style: const TextStyle(
                      color: Colors.white60,
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Text(
                    emotion.name,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _panel(
          Text(
            question.prompt,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 12),
        if (_difficulty.guided && selected == null) ...[
          Text(
            'Piensa en ${emotion.name.toLowerCase()}. Lee todas las opciones con calma.',
            textAlign: TextAlign.center,
            style: TextStyle(color: emotion.color),
          ),
          const SizedBox(height: 12),
        ],
        for (var i = 0; i < options.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _answer(options[i], selected == i, () {
              if (selected != null) return;
              setState(() {
                selected = i;
                rouletteAnswerCorrect = i == correctIndex;
                rouletteAllCorrect = rouletteAllCorrect && i == correctIndex;
                if (i == correctIndex) rouletteCorrect++;
              });
            }),
          ),
        if (selected != null)
          _panel(
            Column(
              children: [
                Text(
                  rouletteAnswerCorrect!
                      ? '¡Muy bien! Has escuchado la emoción.'
                      : 'Gracias por intentarlo. Seguimos aprendiendo juntos.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                _button(step == 2 ? 'Ver resultado' : 'Siguiente pregunta', () {
                  if (step < 2) {
                    setState(() {
                      step++;
                      selected = null;
                      rouletteAnswerCorrect = null;
                    });
                  } else {
                    widget.controller.markRouletteToday(_today);
                    rouletteSuccess = rouletteAllCorrect;
                    if (rouletteSuccess) {
                      widget.controller.finishActivity(
                        'roulette-$_today',
                        reward: 4,
                        emotion: rouletteEmotion,
                        resultData: CorrectAnswersResult(
                          correct: rouletteCorrect,
                          total: 3,
                        ),
                      );
                    } else {
                      widget.controller.finishActivity(
                        'roulette-failed-$_today',
                        reward: 0,
                        xp: 0,
                        resultData: CorrectAnswersResult(
                          correct: rouletteCorrect,
                          total: 3,
                        ),
                      );
                    }
                    setState(() => rouletteFinished = true);
                  }
                }),
              ],
            ),
          ),
      ],
    );
  }

  Widget _rouletteWheelScreen() {
    final emotion = rouletteEmotion == null ? null : emotions[rouletteEmotion!];
    return Column(
      children: [
        const SizedBox(height: 8),
        Text(
          _rouletteLanding && emotion != null
              ? '¡Ha salido ${emotion.name}!'
              : rouletteSpinning
              ? 'La ruleta está girando…'
              : '¿Qué emoción descubrirás?',
          style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w900),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          rouletteSpinning ? 'La rueda va frenando para descubrir la emoción.' : 'Gira y responde las tres preguntas. Necesitas acertarlas todas para desbloquearla.',
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white70),
        ),
        const SizedBox(height: 24),
        AnimatedBuilder(
          animation: _rouletteController,
          builder: (context, _) => _EmotionRouletteWheel(
            size: 276,
            rotation:
                _rouletteTargetAngle *
                Curves.easeOutCubic.transform(_rouletteController.value),
          ),
        ),
        const SizedBox(height: 24),
        if (rouletteSpinning && !_rouletteLanding)
          const SizedBox(
            height: 52,
            child: Center(
              child: CircularProgressIndicator(color: Color(0xFFFFD54F)),
            ),
          )
        else if (rouletteSpinning)
          const SizedBox(height: 52)
        else
          _button('Girar la ruleta', _spinRoulette),
      ],
    );
  }

  int _pickWeightedRouletteIndex() {
    const weights = [5, 6, 8, 10, 11, 13, 14, 15, 18];
    final count = emotions.length;
    final activeWeights = List<int>.generate(
      count,
      (i) => i < weights.length ? weights[i] : 10,
    );
    final totalWeight = activeWeights.fold<int>(0, (sum, w) => sum + w);
    var roll = _random.nextInt(totalWeight);
    for (var i = 0; i < count; i++) {
      roll -= activeWeights[i];
      if (roll < 0) return i;
    }
    return count - 1;
  }

  Future<void> _spinRoulette() async {
    if (rouletteSpinning) return;

    await BackgroundMusicService.instance.pauseForOtherAudio();
    await _audioPlayer.play(AssetSource('audio/ruleta.mp3'));

    final winner = _pickWeightedRouletteIndex();
    const fullTurn = 2 * pi;
    final segment = fullTurn / emotions.length;
    final winnerCenter = -pi / 2 + (winner + .5) * segment;
    final finalAlignment = (-pi / 2 - winnerCenter) % fullTurn;

    setState(() {
      rouletteEmotion = winner;
      _rouletteTargetAngle = 6 * fullTurn + finalAlignment;
      rouletteSpinning = true;
      _rouletteLanding = false;
      step = 0;
      rouletteAllCorrect = true;
      rouletteCorrect = 0;
      selected = null;
    });

    try {
      await _rouletteController.forward(from: 0).orCancel;
    } on TickerCanceled {
      return;
    }
    if (!mounted) return;
    await BackgroundMusicService.instance.resumeAfterOtherAudio();
    setState(() => _rouletteLanding = true);
    await Future<void>.delayed(const Duration(milliseconds: 850));
    if (!mounted) return;
    setState(() {
      rouletteSpinning = false;
      _rouletteLanding = false;
    });
  }

  Widget _intro() => Column(
    children: [
      const SizedBox(height: 12),
      Text(_icons[widget.id] ?? '🎮', style: const TextStyle(fontSize: 76)),
      Text(
        _titles[widget.id] ?? 'Actividad',
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w900),
      ),
      const SizedBox(height: 10),
      _panel(
        Column(
          children: [
            const Text(
              '¡Vamos a aprender jugando!',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Text(
              widget.id == 'roulette'
                  ? 'Piensa en cómo se sienten los demás y gana una nueva emoción para tu colección.'
                  : 'Todas las emociones son válidas. Observa, piensa y responde a tu ritmo.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70, height: 1.4),
            ),
          ],
        ),
      ),
      const SizedBox(height: 18),
      _button(widget.id == 'roulette' ? 'Girar la ruleta' : 'Empezar', () {
        if (widget.id == 'roulette') {
          final locked = List.generate(emotions.length, (i) => i)
              .where(
                (i) => !widget.controller.game.unlockedEmotions.contains(i),
              )
              .toList();
          if (locked.isEmpty) {
            _finish();
          } else {
            setState(() => selected = locked[Random().nextInt(locked.length)]);
          }
        } else {
          setState(() => step = 0);
        }
      }),
      if (selected != null && widget.id == 'roulette') ...[
        const SizedBox(height: 18),
        _panel(
          Column(
            children: [
              EmotionPicture(emotion: emotions[selected!], size: 76),
              Text(
                '¡Has descubierto ${emotions[selected!].name}!',
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                emotions[selected!].description,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 14),
              _button(
                'Añadir a mi colección',
                () => _finish(emotion: selected),
              ),
            ],
          ),
        ),
      ],
    ],
  );

  Widget _quiz() {
    final List<EmotionQuestion> questions = widget.id == 'challenge'
        ? List.generate(_challengeQuestions.length, (index) {
            final row = _challengeQuestions[index];
            final question = emotionQuestionFromBankItem(row);
            return EmotionQuestion(
              prompt: row.prompt,
              options: _orderedOptions('challenge-$index', question.options),
              answer: question.answer,
            );
          })
        : _sessionQuestions;
    final original = questions[step.clamp(0, questions.length - 1)];
    final question = EmotionQuestion(
      prompt: original.prompt,
      options: _quizOptions('quiz-$step', original.options, original.answer),
      answer: original.answer,
    );
    final chosenEmotion = selected == null
        ? null
        : question.options[selected!.clamp(0, question.options.length - 1)];
    final isCorrect = chosenEmotion == question.answer;
    return Column(
      children: [
        const SizedBox(height: 16),
        Text(_icons[widget.id]!, style: const TextStyle(fontSize: 60)),
        Text(
          'Reto ${step + 1} de ${questions.length}',
          style: const TextStyle(
            color: Colors.white60,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 12),
        _panel(
          Text(
            question.prompt,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              height: 1.3,
            ),
          ),
        ),
        const SizedBox(height: 12),
        for (var i = 0; i < question.options.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _answer(
              emotions[question.options[i]].name,
              selected == i,
              () => _answerQuestion(i, question.options[i] == question.answer),
              emotionIndex: question.options[i],
            ),
          ),
        if (selected != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              isCorrect
                  ? '¡Muy bien! Todas las emociones nos dan pistas.'
                  : 'En esta historia buscamos ${emotions[question.answer].name.toLowerCase()}. ${emotions[question.answer].description}',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: isCorrect
                    ? const Color(0xFFB9F6CA)
                    : const Color(0xFFFFCC80),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        if (selected != null) ...[
          const SizedBox(height: 12),
          _button(
            step + 1 == questions.length
                ? 'Ver recompensa'
                : 'Siguiente pregunta',
            () => _nextQuizQuestion(questions.length),
          ),
        ],
      ],
    );
  }

  void _answerQuestion(int index, bool correct) {
    if (selected != null) return;
    if (correct) quizCorrect++;
    setState(() => selected = index);
  }

  void _nextQuizQuestion(int total) {
    if (step + 1 == total) {
      _finish(
        resultData: CorrectAnswersResult(correct: quizCorrect, total: total),
      );
    } else {
      setState(() {
        step++;
        selected = null;
      });
    }
  }

  Widget _trafficLight() {
    const colors = [Color(0xFFEF5350), Color(0xFFFFD54F), Color(0xFF66BB6A)];
    final labels = ['PARA', 'RESPIRA', 'ELIGE'];
    final practiceOptions = _orderedOptions('traffic-$step', switch (step) {
      0 => [
        'Apartarme un momento y parar antes de responder.',
        'Gritar para que me hagan caso.',
        'Empujar a quien me ha molestado.',
      ],
      1 => [
        'Respirar despacio antes de decidir.',
        'Contestar enseguida sin pensar.',
        'Aguantar el enfado sin pedir ayuda.',
      ],
      _ => [
        'Explicar con respeto lo que necesito.',
        'Insultar a quien no me escucha.',
        'Romper algo para desahogarme.',
      ],
    });
    final expected = const [
      'Apartarme un momento y parar antes de responder.',
      'Respirar despacio antes de decidir.',
      'Explicar con respeto lo que necesito.',
    ][step.clamp(0, 2)];
    final practiceCorrect =
        selected != null && practiceOptions[selected!] == expected;
    return Column(
      children: [
        const Text(
          'Cuando una emoción es muy intensa, prueba estos pasos.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white70),
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF12112F),
            borderRadius: BorderRadius.circular(40),
            border: Border.all(color: Colors.white24),
          ),
          child: Column(
            children: List.generate(
              3,
              (i) => AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.all(6),
                width: 86,
                height: 86,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: step == i
                      ? colors[i]
                      : colors[i].withValues(alpha: .25),
                  boxShadow: step == i
                      ? [
                          BoxShadow(
                            color: colors[i].withValues(alpha: .5),
                            blurRadius: 18,
                          ),
                        ]
                      : null,
                ),
                child: Center(
                  child: Text(
                    '${i + 1}',
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        _panel(
          Column(
            children: [
              Text(
                labels[step.clamp(0, 2)],
                style: TextStyle(
                  color: colors[step.clamp(0, 2)],
                  fontSize: 25,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                const [
                  'Deja lo que estás haciendo.',
                  'Haz tres respiraciones lentas.',
                  'Piensa qué puedes hacer con calma.',
                ][step.clamp(0, 2)],
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (!_difficulty.guided) ...[
          const Text(
            'Un compañero se cuela en tu turno y te enfadas. ¿Cómo aplicarías este paso?',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < practiceOptions.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _answer(practiceOptions[i], selected == i, () {
                if (!practiceCorrect) setState(() => selected = i);
              }),
            ),
          if (selected != null)
            Text(
              practiceCorrect
                  ? '¡Bien! Así puedes cuidarte y cuidar a los demás.'
                  : 'Piensa en el paso del semáforo y prueba otra opción.',
              textAlign: TextAlign.center,
            ),
          const SizedBox(height: 12),
        ],
        if (_difficulty.guided || practiceCorrect)
          _button(step >= 2 ? 'Lo he practicado' : 'Siguiente paso', () {
            if (step >= 2) {
              _finish();
            } else {
              setState(() {
                step++;
                selected = null;
              });
            }
          }),
      ],
    );
  }

  Widget _breathing() => BreathingExercise(
    onFinished: _finish,
    cycles: _difficulty.guided ? 2 : 3,
    soundEnabled: widget.controller.preference('Sonido'),
  );

  Widget _movement() {
    final total = min(_difficulty.movementExercises, movementExercises.length);
    final index = step.clamp(0, total - 1);
    final exercise = movementExercises[index];
    final isLast = index == total - 1;
    return Column(
      children: [
        const SizedBox(height: 12),
        Text(
          'Ejercicio ${index + 1} de $total',
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 14,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: (index + 1) / total,
            minHeight: 8,
            backgroundColor: Colors.white12,
            color: const Color(0xFFFFD54F),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          exercise.name,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 12),
        _panel(
          Center(
            child: ExerciseAnimation(
              key: ValueKey(index),
              exercise: exercise,
              size: 230,
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          exercise.instruction,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            height: 1.35,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          '¡Copia al muñeco! Cuando termines, pulsa el botón.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white60, fontSize: 13),
        ),
        const SizedBox(height: 18),
        _button(isLast ? '¡Terminado!' : 'Siguiente ejercicio', () {
          if (isLast) {
            _finish();
          } else {
            setState(() => step++);
          }
        }),
      ],
    );
  }

  Widget _proverbs() {
    final questions = _proverbQuestions;
    final question = questions[step.clamp(0, questions.length - 1)];
    // Proverb choices carry their label and answer as one value. Keep the
    // catalog order so A/B/C/D never drift away from their associated text.
    final choices = proverbChoicesInDisplayOrder(question);
    final correctIndex = choices.indexWhere(
      (choice) => choice.$1 == question.correctOption,
    );
    return Column(
      children: [
        const SizedBox(height: 10),
        Text(
          'Pregunta ${step + 1} de ${questions.length}',
          style: const TextStyle(
            color: Colors.white60,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: (step + 1) / questions.length,
          color: const Color(0xFFF48FB1),
          backgroundColor: Colors.white12,
        ),
        const SizedBox(height: 14),
        _panel(
          Column(
            children: [
              const Text(
                'Completa el refr\u00E1n',
                style: TextStyle(color: Colors.white60),
              ),
              const SizedBox(height: 8),
              Text(
                '\u00AB${question.phraseStart}\u00BB',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        for (var i = 0; i < choices.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _answer(
              '${choices[i].$1}. ${choices[i].$2}',
              selected == i,
              () {
                if (proverbSolved) return;
                setState(() {
                  selected = i;
                  proverbSolved = i == correctIndex;
                });
              },
            ),
          ),
        if (selected != null && !proverbSolved)
          const Padding(
            padding: EdgeInsets.all(8),
            child: Text(
              'Lee de nuevo y prueba otra opci\u00F3n. \u00A1Cada intento cuenta!',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70),
            ),
          ),
        if (proverbSolved)
          _panel(
            Column(
              children: [
                const Text(
                  '\u00A1Correcto!',
                  style: TextStyle(
                    color: Color(0xFFB9F6CA),
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  question.explanation,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 10),
                _button(
                  step == questions.length - 1
                      ? 'Ver recompensa'
                      : 'Siguiente pregunta',
                  () {
                    if (step == questions.length - 1) {
                      _finish(reward: 5);
                    } else {
                      setState(() {
                        step++;
                        selected = null;
                        proverbSolved = false;
                      });
                    }
                  },
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _music() => Column(
    children: [
      const SizedBox(height: 12),
      const Text(
        '¿Qué necesitas ahora?',
        style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
      ),
      const SizedBox(height: 8),
      const Text(
        'Elige cómo quieres acompañar este momento.',
        textAlign: TextAlign.center,
        style: TextStyle(color: Colors.white60),
      ),
      const SizedBox(height: 14),
      for (var i = 0; i < 2; i++)
        Padding(
          padding: const EdgeInsets.only(bottom: 9),
          child: _answer(
            i == 0
                ? '🌧️  Música para relajarse\nSonidos suaves para respirar o descansar.'
                : '📚  Música para concentrarse\nUn fondo tranquilo para leer o estudiar.',
            musicTrack == i,
            () async {
              await _audioPlayer.stop();
              await BackgroundMusicService.instance.resumeAfterOtherAudio();
              setState(() {
                musicTrack = i;
                musicPlaying = false;
              });
            },
          ),
        ),
      const SizedBox(height: 12),
      _panel(
        Row(
          children: [
            IconButton(
              onPressed: () async {
                if (musicPlaying) {
                  await _audioPlayer.pause();
                  await BackgroundMusicService.instance.resumeAfterOtherAudio();
                  setState(() => musicPlaying = false);
                } else {
                  await BackgroundMusicService.instance.pauseForOtherAudio();
                  await _audioPlayer.setReleaseMode(ReleaseMode.loop);
                  final track = musicTrack == 0
                      ? 'audio/lluvia.mp3'
                      : 'audio/concentracion.mp3';

                  await _audioPlayer.play(AssetSource(track));
                  setState(() => musicPlaying = true);
                }
              },
              iconSize: 34,
              color: const Color(0xFFFFD54F),
              icon: Icon(musicPlaying ? Icons.pause_circle : Icons.play_circle),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    musicTrack == 0 ? 'Pausa tranquila' : 'Atención serena',
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                  Text(
                    musicPlaying
                        ? 'Reproduciendo audio'
                        : 'Pulsa reproducir cuando quieras',
                    style: const TextStyle(color: Colors.white60, fontSize: 11),
                  ),
                  const SizedBox(height: 5),
                  LinearProgressIndicator(
                    value: musicPlaying ? .65 : 0,
                    color: const Color(0xFFFFD54F),
                    backgroundColor: Colors.white12,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 8),
      const Text(
        'El sonido no empieza automáticamente. Este control representa audio con licencia.',
        textAlign: TextAlign.center,
        style: TextStyle(color: Colors.white38, fontSize: 10),
      ),
      const SizedBox(height: 16),
      _button('He disfrutado mi momento', () async {
        await _audioPlayer.stop();
        await BackgroundMusicService.instance.resumeAfterOtherAudio();
        if (musicPlaying) {
          musicPlaying = false;
          _finish(reward: 2, xp: 10);
        } else {
          widget.controller.back();
        }
      }),
    ],
  );

  Widget _memory() {
    if (trainPhase == 'intro') {
      return Column(
        children: [
          const SizedBox(height: 20),
          const Text('🚂', style: TextStyle(fontSize: 74)),
          Text(
            '¡${widget.controller.game.mascotName}, todos a bordo!',
            style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w900),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Empezarás con ${_difficulty.trainWagons(1)} vagones y ${_difficulty.trainSeconds(1)} segundos para observar. Cada ronda será un poco más difícil. Asocia cada emoción con su color.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 16),
          _panel(
            const Text(
              'Observa el tren · recuerda las posiciones · encuentra la emoción que te pidamos.',
              textAlign: TextAlign.center,
              style: TextStyle(height: 1.4),
            ),
          ),
          const SizedBox(height: 16),
          _button('Comenzar', _startTrain),
        ],
      );
    }
    if (trainPhase == 'done') {
      final stars = trainCorrect * 2 + 2;
      final xp = trainCorrect * 8 + 12;
      return Column(
        children: [
          const SizedBox(height: 30),
          const Text('🎉🚂🎉', style: TextStyle(fontSize: 52)),
          const Text(
            '¡Viaje completado!',
            style: TextStyle(fontSize: 27, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          Text(
            'Has acertado $trainCorrect de 3 rondas y entrenado tu memoria.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 16),
          _panel(
            Text(
              '⭐ +$stars estrellas     ✨ +$xp XP',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFFFFD54F),
                fontSize: 19,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(height: 16),
          _button('Volver a juegos', widget.controller.back),
        ],
      );
    }
    final targetPosition = trainTarget == null
        ? -1
        : trainOrder.indexOf(trainTarget!);
    final isCorrect = trainSelected == targetPosition;
    final trainQuestion = _bankQuestions.first;
    return Column(
      children: [
        const SizedBox(height: 12),
        Text(
          trainPhase == 'memorize'
              ? '¡Memoriza el tren!'
              : trainPhase == 'ask'
              ? trainQuestion.prompt.replaceFirst(
                  trainQuestion.emotion,
                  emotions[trainTarget!].name,
                )
              : isCorrect
              ? '¡Muy bien! Lo has encontrado.'
              : '¡Buen intento! Ya sabes dónde estaba.',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 8),
        if (trainPhase == 'memorize')
          Text(
            '$trainCountdown',
            style: const TextStyle(
              color: Color(0xFFFFD54F),
              fontSize: 36,
              fontWeight: FontWeight.w900,
            ),
          )
        else
          Text(
            'Ronda $trainRound de 3',
            style: const TextStyle(color: Colors.white60),
          ),
        const SizedBox(height: 12),
        // El tren entra desde la derecha al empezar cada ronda.
        TweenAnimationBuilder<double>(
          key: ValueKey('train-$trainRound'),
          tween: Tween(begin: 1, end: 0),
          duration: const Duration(milliseconds: 1100),
          curve: Curves.easeOutCubic,
          builder: (context, t, child) =>
              Transform.translate(offset: Offset(t * 500, 0), child: child),
          child: Padding(
            padding: const EdgeInsets.only(top: 18),
            child: EmotionTrain(
              wagonCount: trainOrder.length,
              wagonBuilder: (context, position) {
                final emotionIndex = trainOrder[position];
                final show =
                    trainPhase == 'memorize' ||
                    (trainPhase == 'feedback' &&
                        (position == trainSelected ||
                            position == targetPosition));
                Color? highlight;
                if (trainPhase == 'feedback') {
                  if (position == targetPosition) {
                    highlight = const Color(0xFF69F0AE);
                  } else if (position == trainSelected) {
                    highlight = const Color(0xFFFF5252);
                  }
                }
                return TrainWagon(
                  number: position + 1,
                  color: emotions[emotionIndex].color,
                  emotion: show ? emotions[emotionIndex] : null,
                  highlight: highlight,
                  onTap: trainPhase == 'ask'
                      ? () {
                          setState(() {
                            trainSelected = position;
                            trainPhase = 'feedback';
                            if (position == targetPosition) trainCorrect++;
                          });
                        }
                      : null,
                );
              },
            ),
          ),
        ),
        if (trainPhase == 'feedback') ...[
          const SizedBox(height: 12),
          Text(
            '${emotions[trainTarget!].name} viajaba en el vagón ${targetPosition + 1}.',
            style: const TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 12),
          _button(
            trainRound == 3 ? 'Ver recompensa' : 'Siguiente ronda',
            _nextTrain,
          ),
        ],
      ],
    );
  }

  void _startTrain() {
    trainTimer?.cancel();
    final shuffled = List.generate(emotions.length, (index) => index)
      ..shuffle(_random);
    trainOrder = shuffled.take(_difficulty.trainWagons(trainRound)).toList();
    setState(() {
      trainCountdown = _difficulty.trainSeconds(trainRound);
      trainSelected = null;
      trainPhase = 'memorize';
    });
    trainTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (trainCountdown <= 1) {
        timer.cancel();
        setState(() {
          trainTarget = trainOrder[_random.nextInt(trainOrder.length)];
          trainPhase = 'ask';
        });
      } else {
        setState(() => trainCountdown--);
      }
    });
  }

  void _nextTrain() {
    if (trainRound < 3) {
      setState(() => trainRound++);
      _startTrain();
      return;
    }
    final stars = trainCorrect * 2 + 2;
    final xp = trainCorrect * 8 + 12;
    widget.controller.finishActivity(
      'train',
      reward: stars,
      xp: xp,
      resultData: CorrectAnswersResult(correct: trainCorrect, total: 3),
    );
    setState(() => trainPhase = 'done');
  }

  /// Emoción que se dibuja para cada ficha ('X' u 'O').
  Emotion _ticTacToeEmotionFor(String symbol) {
    if (symbol == 'X') return emotions[ticTacToeEmotionIndex];
    if (ticTacToeMode == 'friend') {
      return emotions[ticTacToePlayer2EmotionIndex];
    }
    return emotions[(ticTacToeEmotionIndex + 1) % emotions.length];
  }

  void _resetTicTacToeBoard() {
    board.fillRange(0, board.length, '');
    ticTacToeResult = null;
    ticTacToeResultRecorded = false;
    ticTacToeEmotionAnswer = null;
    ticTacToeRewarded = false;
    ticTacToeQuestion = null;
    ticTacToeTurn = 'X';
  }

  Widget _ticTacToe() {
    if (ticTacToeMode == null) return _ticTacToeModeSelector();
    if (ticTacToeMode == 'friend' && ticTacToeSetupStep < 3) {
      return _ticTacToeFriendSetup();
    }
    return ticTacToeMode == 'friend'
        ? _ticTacToeFriendGame()
        : _ticTacToeAppGame();
  }

  Widget _ticTacToeModeSelector() => Column(
    children: [
      const SizedBox(height: 16),
      const Text(
        '¿Con quién quieres jugar?',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
      ),
      const SizedBox(height: 20),
      _ticTacToeModeCard(
        _currentPetPicture(size: 48),
        'Contra la app',
        'Juega contra tu mascota y gana estrellas',
        () => setState(() {
          _resetTicTacToeBoard();
          ticTacToeMode = 'app';
        }),
      ),
      const SizedBox(height: 12),
      _ticTacToeModeCard(
        Text('👫', style: const TextStyle(fontSize: 40)),
        'Con otro jugador',
        'Jugad por turnos en el mismo móvil',
        () => setState(() {
          _resetTicTacToeBoard();
          ticTacToeMode = 'friend';
          ticTacToeSetupStep = 1;
        }),
      ),
    ],
  );

  Widget _ticTacToeModeCard(
    Widget icon,
    String title,
    String subtitle,
    VoidCallback onTap,
  ) => Material(
    color: Colors.transparent,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Ink(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: const Color(0xFF29215C),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: const Color(0xFF7971B1)),
        ),
        child: Row(
          children: [
            icon,
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.white70),
          ],
        ),
      ),
    ),
  );

  Widget _ticTacToeEmotionPicker({
    required int selectedIndex,
    required ValueChanged<int>? onSelected,
    int? disabledIndex,
  }) => Wrap(
    alignment: WrapAlignment.center,
    spacing: 5,
    runSpacing: 3,
    children: emotions.asMap().entries.map((entry) {
      final isSelected = selectedIndex == entry.key;
      final isDisabled = disabledIndex == entry.key;
      return Opacity(
        opacity: isDisabled ? .3 : 1,
        child: ChoiceChip(
          label: EmotionPicture(emotion: entry.value, size: 30),
          tooltip: isDisabled
              ? '${entry.value.name} (ya elegida)'
              : entry.value.name,
          selected: isSelected,
          visualDensity: VisualDensity.compact,
          padding: EdgeInsets.zero,
          backgroundColor: const Color(0xFF29215C),
          selectedColor: entry.value.color.withValues(alpha: .35),
          side: BorderSide(
            color: isSelected ? entry.value.color : const Color(0xFF7971B1),
          ),
          onSelected: onSelected == null || isDisabled
              ? null
              : (_) => onSelected(entry.key),
        ),
      );
    }).toList(),
  );

  Widget _ticTacToeChangeModeButton() => TextButton.icon(
    onPressed: () => setState(() {
      _resetTicTacToeBoard();
      ticTacToeMode = null;
      ticTacToeSetupStep = 1;
    }),
    icon: const Icon(Icons.swap_horiz, size: 18),
    label: const Text('Cambiar modo de juego'),
  );

  Widget _ticTacToeBoard(void Function(int) onTap) => AspectRatio(
    aspectRatio: 1,
    child: GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 9,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 7,
        crossAxisSpacing: 7,
      ),
      itemBuilder: (context, i) => InkWell(
        onTap: () => onTap(i),
        borderRadius: BorderRadius.circular(20),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF29215C),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFF7971B1)),
          ),
          child: Center(
            child: board[i].isEmpty
                ? const SizedBox.shrink()
                : EmotionPicture(
                    emotion: _ticTacToeEmotionFor(board[i]),
                    size: 66,
                  ),
          ),
        ),
      ),
    ),
  );

  // ----- Modo: dos jugadores -----

  Widget _ticTacToeFriendSetup() {
    final isPlayer1 = ticTacToeSetupStep == 1;
    final selectedIndex = isPlayer1
        ? ticTacToeEmotionIndex
        : ticTacToePlayer2EmotionIndex;
    return Column(
      children: [
        const SizedBox(height: 12),
        Text(
          isPlayer1 ? 'Jugador 1' : 'Jugador 2',
          style: const TextStyle(
            fontSize: 14,
            color: Colors.white70,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Elige tu emoción',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 14),
        EmotionPicture(emotion: emotions[selectedIndex], size: 90),
        const SizedBox(height: 6),
        Text(
          emotions[selectedIndex].name,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 14),
        _ticTacToeEmotionPicker(
          selectedIndex: selectedIndex,
          disabledIndex: isPlayer1 ? null : ticTacToeEmotionIndex,
          onSelected: (index) => setState(() {
            if (isPlayer1) {
              ticTacToeEmotionIndex = index;
            } else {
              ticTacToePlayer2EmotionIndex = index;
            }
          }),
        ),
        const SizedBox(height: 20),
        _button(
          isPlayer1 ? 'Siguiente: Jugador 2' : '¡A jugar!',
          () => setState(() {
            if (isPlayer1) {
              ticTacToeSetupStep = 2;
              // Evita que el Jugador 2 empiece con la misma emoción.
              if (ticTacToePlayer2EmotionIndex == ticTacToeEmotionIndex) {
                ticTacToePlayer2EmotionIndex =
                    (ticTacToeEmotionIndex + 1) % emotions.length;
              }
            } else {
              _resetTicTacToeBoard();
              ticTacToeSetupStep = 3;
            }
          }),
        ),
        if (!isPlayer1)
          TextButton(
            onPressed: () => setState(() => ticTacToeSetupStep = 1),
            child: const Text('Volver al Jugador 1'),
          ),
        _ticTacToeChangeModeButton(),
      ],
    );
  }

  Widget _ticTacToeFriendGame() {
    final turnPlayer = ticTacToeTurn == 'X' ? 'Jugador 1' : 'Jugador 2';
    return Column(
      children: [
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            EmotionPicture(emotion: _ticTacToeEmotionFor('X'), size: 30),
            const Text(
              ' Jugador 1   vs   Jugador 2 ',
              style: TextStyle(color: Colors.white70, fontSize: 13),
            ),
            EmotionPicture(emotion: _ticTacToeEmotionFor('O'), size: 30),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (ticTacToeResult == null) ...[
              EmotionPicture(
                emotion: _ticTacToeEmotionFor(ticTacToeTurn),
                size: 30,
              ),
              const SizedBox(width: 6),
            ],
            Flexible(
              child: Text(
                switch (ticTacToeResult) {
                  'p1' => '¡Gana el Jugador 1! 🎉',
                  'p2' => '¡Gana el Jugador 2! 🎉',
                  'draw' => '¡Empate! Buen juego',
                  _ => 'Turno del $turnPlayer',
                },
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _ticTacToeBoard(_playFriend),
        const SizedBox(height: 16),
        _button('Jugar otra partida', () => setState(_resetTicTacToeBoard)),
        TextButton(
          onPressed: () => setState(() {
            _resetTicTacToeBoard();
            ticTacToeSetupStep = 1;
          }),
          child: const Text('Elegir otras emociones'),
        ),
        _ticTacToeChangeModeButton(),
      ],
    );
  }

  void _playFriend(int i) {
    if (board[i].isNotEmpty || ticTacToeResult != null) return;
    setState(() {
      board[i] = ticTacToeTurn;
      final winner = _winner();
      if (winner != null) {
        ticTacToeResult = winner == 'X' ? 'p1' : 'p2';
      } else if (!board.contains('')) {
        ticTacToeResult = 'draw';
      } else {
        ticTacToeTurn = ticTacToeTurn == 'X' ? 'O' : 'X';
      }
    });
    _recordTicTacToeOutcome(ticTacToeResult);
  }

  // ----- Modo: contra la app -----

  Widget _ticTacToeAppGame() => Column(
    children: [
      const SizedBox(height: 10),
      const Text(
        'Dificultad',
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 6),
      Wrap(
        spacing: 8,
        children: [
          for (final level in const [
            ('easy', 'Fácil'),
            ('normal', 'Normal'),
            ('hard', 'Difícil'),
          ])
            ChoiceChip(
              label: Text(
                level.$2,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              selected: ticTacToeDifficulty == level.$1,
              backgroundColor: const Color(0xFF29215C),
              selectedColor: const Color(0xFF514391),
              side: BorderSide(
                color: ticTacToeDifficulty == level.$1
                    ? const Color(0xFFFFD54F)
                    : const Color(0xFF7971B1),
              ),
              onSelected:
                  !board.any((cell) => cell.isNotEmpty) &&
                      ticTacToeResult == null
                  ? (_) => setState(() => ticTacToeDifficulty = level.$1)
                  : null,
            ),
        ],
      ),
      const SizedBox(height: 10),
      const Text(
        'Elige tu ficha',
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 7),
      _ticTacToeEmotionPicker(
        selectedIndex: ticTacToeEmotionIndex,
        onSelected:
            !board.any((cell) => cell.isNotEmpty) && ticTacToeResult == null
            ? (index) => setState(() => ticTacToeEmotionIndex = index)
            : null,
      ),
      const SizedBox(height: 5),
      Text(
        'Tú: ${_ticTacToeEmotionFor('X').name}  ·  Mascota: ${_ticTacToeEmotionFor('O').name}',
        style: const TextStyle(color: Colors.white70, fontSize: 12),
      ),
      const SizedBox(height: 6),
      Text(switch (ticTacToeResult) {
        'win' => '¡Has ganado! 🎉',
        'loss' => 'Esta vez gana la mascota',
        'draw' => '¡Empate! Buen intento',
        _ =>
          board.any((cell) => cell.isNotEmpty) ? 'Tu turno · X' : '¡Juguemos!',
      }, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w900)),
      const SizedBox(height: 12),
      _ticTacToeBoard(_play),
      const SizedBox(height: 12),
      if (ticTacToeResult == 'win' && !ticTacToeRewarded) ...[
        _panel(
          Column(
            children: [
              Text(
                'Pregunta extra: ${ticTacToeQuestion!.prompt}',
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              for (final emotionIndex in ticTacToeQuestion!.options)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: _answer(emotions[emotionIndex].name, false, () {
                    if (ticTacToeRewarded) return;
                    _awardTicTacToe(emotionIndex == ticTacToeQuestion!.answer);
                  }, emotionIndex: emotionIndex),
                ),
              const Text(
                'Acierta y consigue 2 estrellas extra.',
                style: TextStyle(color: Colors.white60, fontSize: 12),
              ),
            ],
          ),
        ),
      ] else if (ticTacToeRewarded) ...[
        _panel(
          Text(
            ticTacToeEmotionAnswer == true
                ? '¡Correcto! Has ganado 5 estrellas en total: 3 por la victoria y 2 extra.'
                : 'Has ganado 3 estrellas por la victoria. ¡Sigue practicando las emociones!',
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
      ] else if (ticTacToeResult == 'loss') ...[
        const Text(
          'No pasa nada: puedes intentarlo de nuevo.',
          style: TextStyle(color: Colors.white70),
        ),
      ] else if (ticTacToeResult == 'draw') ...[
        const Text(
          'Nadie gana esta partida. ¡Prueba otra vez!',
          style: TextStyle(color: Colors.white70),
        ),
      ],
      const SizedBox(height: 12),
      _button(
        'Empezar una partida nueva',
        () => setState(_resetTicTacToeBoard),
      ),
      _ticTacToeChangeModeButton(),
    ],
  );

  void _play(int i) {
    if (board[i].isNotEmpty || ticTacToeResult != null) return;
    var result = 'playing';
    setState(() {
      board[i] = 'X';
      if (_winner() == 'X') {
        result = 'win';
        ticTacToeQuestion =
            _ticTacToeQuestions[_random.nextInt(_ticTacToeQuestions.length)]
                .shuffled(_random);
      } else if (board.contains('')) {
        board[_computerMove()] = 'O';
        if (_winner() == 'O') result = 'loss';
      } else {
        result = 'draw';
      }
      if (result == 'playing' && !board.contains('')) result = 'draw';
      ticTacToeResult = result == 'playing' ? null : result;
    });
    _recordTicTacToeOutcome(ticTacToeResult);
  }

  void _recordTicTacToeOutcome(String? result) {
    if (ticTacToeResultRecorded || result == null) return;
    final outcome = switch (result) {
      'win' || 'p1' => GameOutcome.win,
      'loss' || 'p2' => GameOutcome.loss,
      'draw' => GameOutcome.draw,
      _ => null,
    };
    if (outcome == null) return;
    ticTacToeResultRecorded = true;
    widget.controller.recordActivityResult(
      'tictactoe',
      OutcomeGameResult(outcome),
    );
  }

  void _awardTicTacToe(bool bonus) {
    if (ticTacToeRewarded) return;
    ticTacToeRewarded = true;
    ticTacToeEmotionAnswer = bonus;
    widget.controller.finishActivity(
      'tictactoe',
      reward: bonus ? 5 : 3,
      xp: bonus ? 20 : 15,
      repeatable: true,
      persistResult: false,
    );
    setState(() {});
  }

  int? _winningMove(String symbol) {
    for (var index = 0; index < board.length; index++) {
      if (board[index].isNotEmpty) continue;
      board[index] = symbol;
      final wins = _winner() == symbol;
      board[index] = '';
      if (wins) return index;
    }
    return null;
  }

  int _computerMove() {
    final empty = List.generate(
      9,
      (i) => i,
    ).where((i) => board[i].isEmpty).toList();

    if (ticTacToeDifficulty == 'easy') {
      return empty[_random.nextInt(empty.length)];
    }

    if (ticTacToeDifficulty == 'normal') {
      final winningMove = _winningMove('O');
      if (winningMove != null) return winningMove;
      final blockingMove = _winningMove('X');
      if (blockingMove != null) return blockingMove;
      return empty[_random.nextInt(empty.length)];
    }

    if (ticTacToeDifficulty == 'hard') {
      final winningMove = _winningMove('O');
      if (winningMove != null) return winningMove;
      final blockingMove = _winningMove('X');
      if (blockingMove != null) return blockingMove;
      if (board[4].isEmpty) return 4;
      final corners = [0, 2, 6, 8].where((i) => board[i].isEmpty).toList();
      if (corners.isNotEmpty) {
        return corners[_random.nextInt(corners.length)];
      }
      return empty[_random.nextInt(empty.length)];
    }

    return empty[_random.nextInt(empty.length)];
  }

  String? _winner() {
    const lines = [
      [0, 1, 2],
      [3, 4, 5],
      [6, 7, 8],
      [0, 3, 6],
      [1, 4, 7],
      [2, 5, 8],
      [0, 4, 8],
      [2, 4, 6],
    ];
    for (final line in lines) {
      if (board[line[0]].isNotEmpty &&
          board[line[0]] == board[line[1]] &&
          board[line[1]] == board[line[2]]) {
        return board[line[0]];
      }
    }
    return null;
  }

  /// Pantalla para preparar un mensaje privado al profesor/a.
  Widget _teacherMessageView() {
    if (teacherMessageConfirmed) {
      return Column(
        children: [
          const SizedBox(height: 24),
          const Text('\u{1F48C}', style: TextStyle(fontSize: 64)),
          const SizedBox(height: 8),
          const Text(
            '\u00A1Has sido muy valiente!',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 10),
          _panel(
            Text(
              'El servicio de correo aceptó tu mensaje para el profesor vinculado:\n\n\u00AB${_teacherMessage.text}\u00BB',
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w700, height: 1.4),
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'El servicio de correo acept\u00F3 el mensaje. Si necesitas ayuda urgente, busca tambi\u00E9n a un adulto de confianza.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white70, height: 1.35),
          ),
          const SizedBox(height: 18),
          _button('Volver al inicio', widget.controller.back),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 4),
        const Text(
          'Escribe un mensaje para el profesor vinculado a este alumno. El destinatario se obtiene de forma segura en el servidor.',
          style: TextStyle(
            color: Colors.white60,
            fontSize: 14,
            height: 1.4,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'Puedes revisar el mensaje antes de enviarlo',
          style: TextStyle(
            color: Colors.white70,
            fontSize: 14,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _teacherMessage,
          enabled: !_teacherMessageSending && !_teacherMessageDeliveryUnknown,
          inputFormatters: const [
            UnicodeCodePointLengthFormatter(maxTeacherSosMessageCodePoints),
          ],
          minLines: 4,
          maxLines: 6,
          onChanged: (_) => setState(() {}),
          textCapitalization: TextCapitalization.sentences,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            height: 1.4,
          ),
          decoration: InputDecoration(
            filled: true,
            fillColor: const Color(0xFF2A2559),
            counterStyle: const TextStyle(color: Colors.white38),
            counterText:
                '${_teacherMessage.text.runes.length}/$maxTeacherSosMessageCodePoints',
            contentPadding: const EdgeInsets.all(18),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20),
              borderSide: const BorderSide(color: Color(0xFF4A4483)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20),
              borderSide: const BorderSide(color: Color(0xFF4A4483)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20),
              borderSide: const BorderSide(color: Color(0xFFFF6B7A), width: 2),
            ),
          ),
        ),
        if (_teacherMessageError != null) ...[
          const SizedBox(height: 8),
          Text(
            _teacherMessageError!,
            style: const TextStyle(
              color: Color(0xFFFFB4AB),
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
        const SizedBox(height: 12),
        _redButton(
          _teacherMessageSending
              ? 'Enviando...'
              : _teacherMessageDeliveryUnknown
              ? 'Reintentar de forma segura'
              : 'Revisar y enviar',
          _reviewTeacherMessage,
        ),
      ],
    );
  }

  Future<void> _reviewTeacherMessage() async {
    if (_teacherMessageSending) return;
    final text = _teacherMessage.text;
    if (text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Escribe un mensaje antes de continuar.')),
      );
      return;
    }
    FocusScope.of(context).unfocus();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2A2559),
        title: const Text('\u00BFEst\u00E1 todo bien?'),
        content: Text(
          _teacherMessageDeliveryUnknown
              ? 'Se consultar\u00E1 el mismo env\u00EDo sin volver a mandar un correo duplicado:\n\n\u00AB$text\u00BB'
              : 'Solo se compartir\u00E1 este mensaje:\n\n\u00AB$text\u00BB',
          style: const TextStyle(height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Editar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFE53945),
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Enviar'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    if (widget.teacherSosGateway == null &&
        !SupabaseSessionService.isConfigured) {
      setState(() {
        _teacherMessageError = 'El env\u00EDo no est\u00E1 configurado en esta versi\u00F3n. Busca a un adulto de confianza.';
      });
      return;
    }

    final requestId = _teacherMessageRequestId ??= const Uuid().v4();

    setState(() {
      _teacherMessageSending = true;
      _teacherMessageError = null;
    });
    try {
      final gateway =
          widget.teacherSosGateway ??
          SupabaseTeacherSosMessageGateway(SupabaseSessionService.instance);
      await TeacherSosMessageService(gateway).send(text, requestId: requestId);
      if (mounted) setState(() => teacherMessageConfirmed = true);
    } on TeacherSosMessageException catch (error) {
      if (!mounted) return;
      final message = switch (error.failure) {
        TeacherSosMessageFailure.notConfigured =>
          'El env\u00EDo no est\u00E1 configurado en esta versi\u00F3n.',
        TeacherSosMessageFailure.sessionUnavailable => 'No se pudo recuperar la sesi\u00F3n. Comprueba la conexi\u00F3n antes de intentarlo otra vez.',
        TeacherSosMessageFailure.unauthenticated => 'No se pudo validar la sesi\u00F3n del alumno. Vuelve a intentarlo m\u00E1s tarde.',
        TeacherSosMessageFailure.noLinkedTeacher => 'No hay un profesor activo vinculado a este alumno. Pide ayuda a un adulto de confianza.',
        TeacherSosMessageFailure.deliveryUnknown => 'No se pudo confirmar el env\u00EDo. Puedes comprobarlo de forma segura con el mismo identificador; el servidor no volver\u00E1 a enviar ese correo.',
        TeacherSosMessageFailure.rejected => 'El servicio de correo rechaz\u00F3 el mensaje. Int\u00E9ntalo m\u00E1s tarde o habla con un adulto.',
        TeacherSosMessageFailure.tooLong =>
          'El mensaje supera los 300 puntos de c\u00F3digo permitidos.',
        TeacherSosMessageFailure.requestInFlight =>
          'Este env\u00EDo ya se est\u00E1 procesando.',
        TeacherSosMessageFailure.requestIdConflict => 'No se pudo validar el identificador del env\u00EDo. Inicia una nueva solicitud.',
        TeacherSosMessageFailure.unavailable => 'No se pudo enviar el mensaje. Comprueba la conexi\u00F3n e int\u00E9ntalo m\u00E1s tarde.',
      };
      setState(() {
        _teacherMessageError = message;
        if (error.failure == TeacherSosMessageFailure.rejected ||
            error.failure == TeacherSosMessageFailure.requestIdConflict) {
          _teacherMessageRequestId = null;
          _teacherMessageDeliveryUnknown = false;
        }
        _teacherMessageDeliveryUnknown =
            error.failure == TeacherSosMessageFailure.deliveryUnknown;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _teacherMessageError = 'No se pudo enviar el mensaje. Comprueba la conexi\u00F3n e int\u00E9ntalo m\u00E1s tarde.';
        });
      }
    } finally {
      if (mounted) setState(() => _teacherMessageSending = false);
    }
  }

  Widget _redButton(String text, VoidCallback onTap) => SizedBox(
    width: double.infinity,
    height: 58,
    child: DecoratedBox(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFF4D5E), Color(0xFFE53945)],
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [BoxShadow(color: Color(0x55E53945), blurRadius: 14)],
      ),
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        child: Text(
          text,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
        ),
      ),
    ),
  );

  Widget _sos() {
    const contexts = [
      'Ha pasado algo en el colegio.',
      'Ha pasado algo con mis amigos.',
      'Ha pasado algo en casa.',
      'Me siento mal, pero no sé por qué.',
      'No quiero contarlo todavía.',
    ];
    const supports = [
      'Hablar con alguien de confianza.',
      'Hacer un ejercicio de respiración.',
      'Escuchar música tranquila.',
      'Tomarme un momento para descansar.',
      'Pedir ayuda a mi profesor/a.',
      'Todavía no lo sé.',
    ];
    final message = switch (sosStage) {
      0 =>
        'Hola, soy ${widget.controller.game.mascotName}. Estoy aquí contigo. ¿Quieres contarme qué ha pasado?',
      1 => 'Gracias por decírmelo. ¿Cómo te has sentido? Puedes elegir más de una emoción.',
      2 => 'No tienes que saberlo todo ahora. ¿Ha pasado hoy o lleva ocurriendo desde hace tiempo?',
      3 => 'Te estoy escuchando. ¿Qué crees que te ayudaría ahora mismo?',
      _ => 'Gracias por confiar en mí. No tienes que resolverlo todo ahora.',
    };
    Widget option(String text, VoidCallback onTap) => Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: _answer(text, sosSupport == text || sosContext == text, onTap),
    );
    return Column(
      children: [
        const SizedBox(height: 6),
        _currentPetPicture(size: 88),
        _panel(
          Column(
            children: [
              Text(
                '${widget.controller.game.mascotName} te escucha',
                style: const TextStyle(
                  color: Color(0xFFCE93D8),
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (sosStage == 0) ...[
          for (final item in contexts)
            option(
              item,
              () => setState(() {
                sosContext = item;
                sosStage = 1;
              }),
            ),
          TextButton(
            onPressed: () => setState(() => sosStage = 1),
            child: const Text('Saltar esta pregunta'),
          ),
          const Text(
            'Puedes elegir qué contar. Nada se comparte sin que lo revises y confirmes.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white54, fontSize: 11),
          ),
        ] else if (sosStage == 1) ...[
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: emotions
                .asMap()
                .entries
                .map(
                  (entry) => FilterChip(
                    selected: sosEmotions.contains(entry.key),
                    avatar: EmotionPicture(emotion: entry.value, size: 28),
                    label: Text(
                      entry.value.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    visualDensity: VisualDensity.compact,
                    onSelected: (value) => setState(() {
                      if (value) {
                        sosEmotions.add(entry.key);
                      } else {
                        sosEmotions.remove(entry.key);
                      }
                    }),
                    backgroundColor: const Color(0xFF211957),
                    selectedColor: const Color(0xFF514391),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 10),
          _button(
            sosEmotions.isEmpty ? 'No sé qué siento todavía' : 'Continuar',
            () => setState(() => sosStage = 2),
          ),
          TextButton(
            onPressed: () => setState(() => sosStage = 3),
            child: const Text('Saltar esta pregunta'),
          ),
        ] else if (sosStage == 2) ...[
          for (final item in [
            'Ha pasado hoy.',
            'Lleva pasando un tiempo.',
            'Me ha pasado antes.',
            'No estoy seguro/a.',
          ])
            option(item, () => setState(() => sosStage = 3)),
          TextButton(
            onPressed: () => setState(() => sosStage = 3),
            child: const Text('Prefiero seguir sin responder'),
          ),
        ] else if (sosStage == 3) ...[
          for (final item in supports)
            option(item, () {
              setState(() => sosSupport = item);
              if (item.contains('respiración')) {
                widget.controller.openActivity('lab');
              } else if (item.contains('música')) {
                widget.controller.openActivity('music');
              } else if (item.contains('profesor')) {
                widget.controller.openActivity('sos-teacher');
              } else {
                setState(() => sosStage = 5);
              }
            }),
        ] else ...[
          const Text(
            'Has pensado qué podría ayudarte. Puedes volver a esta conversación cuando quieras.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 14),
          _button('Volver al inicio', widget.controller.back),
          const SizedBox(height: 8),
          _answer(
            'Hacer una respiración 🌬️',
            false,
            () => widget.controller.openActivity('lab'),
          ),
          _answer(
            'Escuchar música tranquila 🎵',
            false,
            () => widget.controller.openActivity('music'),
          ),
        ],
      ],
    );
  }

  void _finish({
    int reward = 3,
    int? xp,
    int? emotion,
    GameResultData? resultData,
  }) {
    final rewardEmotion =
        emotion ??
        (widget.id == 'challenge' ? widget.controller.challengeEmotion : null);
    widget.controller.finishActivity(
      widget.id,
      reward: reward,
      xp: xp,
      emotion: rewardEmotion,
      resultData: resultData,
    );
    if (!mounted) return;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF25205A),
        title: const Text(
          '¡Lo has conseguido! 🎉',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900),
        ),
        content: Text(
          'Has ganado $reward estrellas. ¡${widget.controller.game.mascotName} está muy orgulloso de ti!',
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          Center(
            child: TextButton(
              onPressed: () {
                Navigator.pop(context);
                widget.controller.back();
              },
              child: const Text(
                'Seguir jugando',
                style: TextStyle(
                  color: Color(0xFFFFD54F),
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _currentPetPicture({required double size}) {
    final game = widget.controller.game;
    final pet =
        availablePets[game.avatarIdx.clamp(0, availablePets.length - 1)];
    return PetMoodPicture(pet: pet, mood: game.mascotMood, size: size);
  }

  Widget _panel(Widget child) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(17),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .07),
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: Colors.white24),
    ),
    child: child,
  );
  Widget _answer(
    String text,
    bool active,
    VoidCallback onTap, {
    int? emotionIndex,
  }) => SizedBox(
    width: double.infinity,
    child: Material(
      color: active ? const Color(0xFF514391) : const Color(0xFF211957),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: active ? const Color(0xFFFFD54F) : Colors.white24,
            ),
          ),
          child: Row(
            children: [
              if (emotionIndex != null) ...[
                EmotionPicture(emotion: emotions[emotionIndex], size: 32),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Text(
                  text,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
  Widget _button(String text, VoidCallback onTap) => SizedBox(
    width: double.infinity,
    height: 50,
    child: DecoratedBox(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFD54F), Color(0xFFFFAB40)],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          foregroundColor: const Color(0xFF171333),
          padding: EdgeInsets.zero,
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          visualDensity: VisualDensity.compact,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: Text(
          text,
          maxLines: 1,
          softWrap: false,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: const TextStyle(fontWeight: FontWeight.w900),
        ),
      ),
    ),
  );
}

class _EmotionRouletteWheel extends StatelessWidget {
  const _EmotionRouletteWheel({required this.size, required this.rotation});

  final double size;
  final double rotation;

  @override
  Widget build(BuildContext context) {
    final center = size / 2;
    final iconSize = size * .14;
    final iconRadius = size * .32;
    final segment = 2 * pi / emotions.length;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Transform.rotate(
            angle: rotation,
            child: SizedBox.square(
              dimension: size,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: CustomPaint(painter: _EmotionRoulettePainter()),
                  ),
                  for (var index = 0; index < emotions.length; index++)
                    Positioned(
                      left:
                          center +
                          cos(-pi / 2 + (index + .5) * segment) * iconRadius -
                          iconSize / 2,
                      top:
                          center +
                          sin(-pi / 2 + (index + .5) * segment) * iconRadius -
                          iconSize / 2,
                      child: Transform.rotate(
                        angle: -rotation,
                        child: EmotionPicture(
                          emotion: emotions[index],
                          size: iconSize,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Container(
            width: size * .19,
            height: size * .19,
            decoration: BoxDecoration(
              color: const Color(0xFF211957),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 3),
              boxShadow: const [
                BoxShadow(color: Colors.black45, blurRadius: 8),
              ],
            ),
            child: const Icon(Icons.star_rounded, color: Color(0xFFFFD54F)),
          ),
          Positioned(
            top: -25,
            child: Icon(
              Icons.arrow_drop_down,
              size: size * .22,
              color: const Color(0xFFFFD54F),
              shadows: const [Shadow(color: Colors.black54, blurRadius: 6)],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmotionRoulettePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide / 2;
    final bounds = Rect.fromCircle(center: center, radius: radius);
    final segment = 2 * pi / emotions.length;

    for (var index = 0; index < emotions.length; index++) {
      final start = -pi / 2 + index * segment;
      final end = start + segment;
      final wedge = Path()
        ..moveTo(center.dx, center.dy)
        ..arcTo(bounds, start, segment, false)
        ..close();
      canvas.drawPath(
        wedge,
        Paint()
          ..color = emotions[index].color
          ..style = PaintingStyle.fill,
      );
      canvas.drawLine(
        center,
        Offset(center.dx + cos(end) * radius, center.dy + sin(end) * radius),
        Paint()
          ..color = Colors.white.withValues(alpha: .8)
          ..strokeWidth = 2,
      );
    }

    canvas.drawCircle(
      center,
      radius - 1,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
