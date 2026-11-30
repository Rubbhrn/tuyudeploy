import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../database/app_database.dart';
import '../models/accessory.dart';
import '../models/emotion.dart';
import '../models/game_state.dart';
import '../models/game_result_data.dart';
import '../models/pet.dart';
import '../models/proverb_question.dart';
import '../models/question_bank_item.dart';
import '../repositories/player_repository.dart';
import '../repositories/proverb_repository.dart';
import '../repositories/question_bank_repository.dart';
import 'sync_scheduler.dart';

class StorageService
    implements
        PlayerRepository,
        ActivityRepository,
        EmotionRecordRepository,
        SettingsRepository,
        QuestionBankRepository,
        ProverbRepository {
  static const _playerKey = 'tuyu-game-state';
  static const _eventIds = Uuid();
  static final AppDatabase _sharedDatabase = AppDatabase();
  final AppDatabase _database;
  Future<void>? _questionBankInitialization;
  Future<void>? _proverbCatalogInitialization;
  final Future<String> Function() _proverbAssetLoader;
  LegacyPlayerStore? legacyStore;
  LegacyPlayerStore get _legacyPreferences =>
      legacyStore ??= SharedPreferencesLegacyPlayerStore();

  StorageService({
    AppDatabase? database,
    this.legacyStore,
    Future<String> Function()? proverbAssetLoader,
  }) : _database = database ?? _sharedDatabase,
       _proverbAssetLoader =
           proverbAssetLoader ??
           (() => rootBundle.loadString('assets/data/proverbs.json'));

  AppDatabase get database => _database;

  @override
  Future<void> savePlayer(GameState game) async {
    await _ensureCatalogs();
    await _ensureQuestionBank();
    await _database.transaction(() async {
      final students = await _database.select(_database.students).get();
      final studentId = students.isEmpty
          ? await _database
                .into(_database.students)
                .insert(
                  StudentsCompanion.insert(
                    name: game.playerName,
                    schoolStage: game.grade,
                    teacherEmail: Value(game.teacherEmail),
                  ),
                )
          : students.first.id;
      if (students.isNotEmpty) {
        await (_database.update(
          _database.students,
        )..where((row) => row.id.equals(studentId))).write(
          StudentsCompanion(
            name: Value(game.playerName),
            schoolStage: Value(game.grade),
            teacherEmail: Value(game.teacherEmail),
          ),
        );
      }

      await _saveSelectedPet(studentId, game);
      await _saveAccessories(studentId, game);
      await _saveBackgrounds(studentId, game);
      final setting = await (_database.select(
        _database.studentSettings,
      )..where((row) => row.studentId.equals(studentId))).getSingleOrNull();
      if (setting == null) {
        await _database
            .into(_database.studentSettings)
            .insert(StudentSettingsCompanion.insert(studentId: studentId));
      }
      final progress = await (_database.select(
        _database.studentProgress,
      )..where((row) => row.studentId.equals(studentId))).getSingleOrNull();
      final values = StudentProgressCompanion(
        studentId: Value(studentId),
        stars: Value(game.starBalance < 0 ? 0 : game.starBalance),
        totalExperience: Value(game.experience),
        updatedAt: Value(DateTime.now()),
        lifetimeStars: Value(game.stars),
        wellbeing: Value(game.wellbeing),
        currentEmotionIndex: Value(game.currentEmotion),
        mascotMood: Value(game.mascotMood),
        rouletteDate: Value(game.rouletteDate),
        completedGameIds: Value(jsonEncode(game.completedGames.toList())),
        unlockedEmotionIndices: Value(
          jsonEncode(game.unlockedEmotions.toList()),
        ),
      );
      if (progress == null) {
        await _database
            .into(_database.studentProgress)
            .insert(
              StudentProgressCompanion.insert(
                studentId: studentId,
                stars: Value(game.starBalance < 0 ? 0 : game.starBalance),
                totalExperience: Value(game.experience),
                updatedAt: Value(DateTime.now()),
                lifetimeStars: Value(game.stars),
                wellbeing: Value(game.wellbeing),
                currentEmotionIndex: Value(game.currentEmotion),
                mascotMood: Value(game.mascotMood),
                rouletteDate: Value(game.rouletteDate),
                completedGameIds: Value(
                  jsonEncode(game.completedGames.toList()),
                ),
                unlockedEmotionIndices: Value(
                  jsonEncode(game.unlockedEmotions.toList()),
                ),
              ),
            );
      } else {
        await (_database.update(
          _database.studentProgress,
        )..where((row) => row.studentId.equals(studentId))).write(values);
      }
    });
  }

  @override
  Future<void> persistActivity(
    GameState game,
    String activityId, {
    required int starsEarned,
    required int experienceEarned,
    GameResultData? resultData,
  }) async {
    final gameName = _gameNameFor(activityId);
    if (gameName == null) {
      await savePlayer(game);
      return;
    }
    await _database.transaction(() async {
      await savePlayer(game);
      final student = await _database.select(_database.students).getSingle();
      final catalogGame = await (_database.select(
        _database.games,
      )..where((row) => row.name.equals(gameName))).getSingle();
      final resultId = await _database
          .into(_database.gameResults)
          .insert(
            GameResultsCompanion.insert(
              studentId: student.id,
              gameId: catalogGame.id,
              starsEarned: Value(starsEarned),
              experienceEarned: Value(experienceEarned),
              resultData: Value(
                resultData == null ? null : jsonEncode(resultData.toJson()),
              ),
            ),
          );
      await _database
          .into(_database.syncQueue)
          .insert(
            SyncQueueCompanion.insert(
              eventId: _eventIds.v4(),
              localStudentId: student.id,
              eventType: 'game',
              sourceRecordId: resultId,
            ),
          );
    });
    SyncScheduler.notifyPending();
  }

  @override
  Future<void> persistEmotionRecord(
    GameState game,
    int emotionIndex, {
    required List<(String, String)> answers,
    required String notes,
    required List<int> stickers,
  }) async {
    await _database.transaction(() async {
      await savePlayer(game);
      final student = await _database.select(_database.students).getSingle();
      final emotion = await (_database.select(
        _database.emotions,
      )..where((row) => row.displayOrder.equals(emotionIndex))).getSingle();
      final recordId = await _database
          .into(_database.emotionRecords)
          .insert(
            EmotionRecordsCompanion.insert(
              studentId: student.id,
              emotionId: emotion.id,
              notes: Value(notes.trim().isEmpty ? null : notes.trim()),
              stickers: Value(jsonEncode(stickers)),
            ),
          );
      for (var i = 0; i < answers.length; i++) {
        await _database
            .into(_database.emotionAnswers)
            .insert(
              EmotionAnswersCompanion.insert(
                emotionRecordId: recordId,
                question: answers[i].$1,
                answer: answers[i].$2,
                answerOrder: i,
              ),
            );
      }
      await _database
          .into(_database.syncQueue)
          .insert(
            SyncQueueCompanion.insert(
              eventId: _eventIds.v4(),
              localStudentId: student.id,
              eventType: 'emotion',
              sourceRecordId: recordId,
            ),
          );
    });
    SyncScheduler.notifyPending();
  }

  @override
  Future<Map<String, bool>> loadSettings() async {
    final student = await _database
        .select(_database.students)
        .getSingleOrNull();
    if (student == null) return const {};
    final settings = await (_database.select(
      _database.studentSettings,
    )..where((row) => row.studentId.equals(student.id))).getSingleOrNull();
    if (settings == null) return const {};
    return {
      'Sonido': settings.soundEnabled,
      'Música': settings.musicEnabled,
      'Texto grande': settings.textSize > 0,
      'Reducir movimiento': !settings.animationsEnabled,
      'Alto contraste': settings.highContrast,
    };
  }

  @override
  Future<void> saveSetting(String name, bool value) async {
    final student = await _database
        .select(_database.students)
        .getSingleOrNull();
    if (student == null) return;
    final existing = await (_database.select(
      _database.studentSettings,
    )..where((row) => row.studentId.equals(student.id))).getSingleOrNull();
    if (existing == null) return;
    final update = switch (name) {
      'Sonido' => StudentSettingsCompanion(soundEnabled: Value(value)),
      'Música' => StudentSettingsCompanion(musicEnabled: Value(value)),
      'Texto grande' => StudentSettingsCompanion(
        textSize: Value(value ? 1 : 0),
      ),
      'Reducir movimiento' => StudentSettingsCompanion(
        animationsEnabled: Value(!value),
      ),
      'Alto contraste' => StudentSettingsCompanion(highContrast: Value(value)),
      _ => const StudentSettingsCompanion(),
    };
    await (_database.update(
      _database.studentSettings,
    )..where((row) => row.studentId.equals(student.id))).write(update);
  }

  @override
  Future<GameState?> loadPlayer() async {
    await _ensureQuestionBank();
    final saved = await _legacyPreferences.read(_playerKey);
    final stored = await _loadFromDatabase();
    if (stored != null) {
      if (saved != null && saved.isNotEmpty) {
        try {
          final legacyJson = jsonDecode(saved);
          if (legacyJson is Map<String, dynamic> &&
              _samePersistedPlayer(GameState.fromJson(legacyJson), stored)) {
            await _legacyPreferences.remove(_playerKey);
          }
        } on FormatException {
          // Keep unreadable legacy data for recovery instead of deleting it.
        }
      }
      return stored;
    }
    if (saved == null || saved.isEmpty) return null;

    dynamic decoded;
    try {
      decoded = jsonDecode(saved);
    } on FormatException {
      return null;
    }
    if (decoded is! Map<String, dynamic> ||
        (decoded['playerName'] as String? ?? '').trim().isEmpty) {
      return null;
    }
    final legacy = GameState.fromJson(decoded);
    await savePlayer(legacy);
    final migrated = await _loadFromDatabase();
    if (migrated == null || !_samePersistedPlayer(legacy, migrated)) {
      throw StateError(
        'No se pudo verificar la migración de SharedPreferences.',
      );
    }
    // Remove the legacy copy only after the normalized data has been read back.
    await _legacyPreferences.remove(_playerKey);
    return migrated;
  }

  @override
  Future<void> clearPlayer() async {
    final saved = await _legacyPreferences.read(_playerKey);
    if (saved == null || saved.isEmpty) return;
    final stored = await _loadFromDatabase();
    if (stored == null) return;
    try {
      final decoded = jsonDecode(saved);
      if (decoded is Map<String, dynamic> &&
          _samePersistedPlayer(GameState.fromJson(decoded), stored)) {
        await _legacyPreferences.remove(_playerKey);
      }
    } on FormatException {
      // Preserve unreadable legacy data until it can be recovered.
    }
  }

  Future<GameState?> _loadFromDatabase() async {
    final student = await _database
        .select(_database.students)
        .getSingleOrNull();
    if (student == null) return null;
    final progress = await (_database.select(
      _database.studentProgress,
    )..where((row) => row.studentId.equals(student.id))).getSingleOrNull();
    if (progress == null) return null;
    final selected =
        await (_database.select(_database.studentPets)..where(
              (row) =>
                  row.studentId.equals(student.id) &
                  row.isSelected.equals(true),
            ))
            .getSingleOrNull();
    final pet = selected == null
        ? null
        : await (_database.select(
            _database.pets,
          )..where((row) => row.id.equals(selected.petId))).getSingleOrNull();
    final avatar = availablePets.indexWhere((item) => item.name == pet?.name);
    final game =
        GameState(
            playerName: student.name,
            avatarIdx: avatar < 0 ? 0 : avatar,
            mascotName: selected?.customName?.isNotEmpty == true
                ? selected!.customName!
                : (pet?.name ?? availablePets.first.name),
            grade: student.schoolStage,
            teacherEmail: student.teacherEmail ?? '',
            stars: progress.lifetimeStars,
            starBalance: progress.stars,
            experience: selected?.experience ?? progress.totalExperience,
            wellbeing: progress.wellbeing,
            unlockedEmotions: _decodeInts(progress.unlockedEmotionIndices),
            completedGames: _decodeStrings(progress.completedGameIds),
          )
          ..currentEmotion = progress.currentEmotionIndex
          ..mascotMood = progress.mascotMood
          ..rouletteDate = progress.rouletteDate;

    final ownedAccessories = await (_database.select(
      _database.studentAccessories,
    )..where((row) => row.studentId.equals(student.id))).get();
    for (final owned in ownedAccessories) {
      final catalog = await (_database.select(
        _database.accessories,
      )..where((row) => row.id.equals(owned.accessoryId))).getSingleOrNull();
      if (catalog == null) continue;
      game.ownedAccessories.add(catalog.name);
      if (owned.isEquipped) game.equippedAccessories.add(catalog.name);
    }
    final backgrounds = await (_database.select(
      _database.studentBackgrounds,
    )..where((row) => row.studentId.equals(student.id))).get();
    for (final owned in backgrounds) {
      final catalog = await (_database.select(
        _database.backgrounds,
      )..where((row) => row.id.equals(owned.backgroundId))).getSingleOrNull();
      if (catalog == null) continue;
      game.ownedAccessories.add(catalog.name);
      if (owned.isSelected) game.equippedAccessories.add(catalog.name);
    }
    return game;
  }

  @override
  Future<List<QuestionBankItem>> loadGameQuestions(
    String gameId, {
    String? schoolStage,
    String? emotion,
  }) async {
    if (gameId == 'proverbs') return const [];
    await _ensureQuestionBank();
    final query = _database.select(_database.gameQuestions)
      ..where((row) => row.enabled.equals(true) & row.gameId.equals(gameId));
    if (schoolStage != null) {
      query.where((row) => row.schoolStage.isIn(['all', schoolStage]));
    }
    if (emotion != null) {
      query.where((row) => row.emotion.equals(emotion));
    }
    query.orderBy([(row) => OrderingTerm.asc(row.displayOrder)]);
    final rows = await query.get();
    return rows
        .map(
          (row) => QuestionBankItem(
            id: row.id,
            gameId: row.gameId,
            emotion: row.emotion,
            schoolStage: row.schoolStage,
            prompt: row.prompt,
            correctAnswer: row.correctAnswer,
            incorrectAnswers: (jsonDecode(
              row.incorrectAnswersJson,
            ) as List<dynamic>).cast<String>(),
            displayOrder: row.displayOrder,
            enabled: row.enabled,
            explanation: row.explanation,
          ),
        )
        .toList();
  }

  @override
  Future<List<ProverbQuestion>> loadProverbs({
    required String schoolStage,
  }) async {
    if (schoolStage != 'lower' && schoolStage != 'upper') {
      throw ArgumentError.value(schoolStage, 'schoolStage');
    }
    await _ensureProverbCatalog();
    final rows = await (_database.select(
      _database.proverbs,
    )..where((row) => row.schoolStage.equals(schoolStage))).get();
    return rows
        .map(
          (row) => ProverbQuestion(
            id: row.id,
            phraseStart: row.phraseStart,
            optionA: row.optionA,
            optionB: row.optionB,
            optionC: row.optionC,
            optionD: row.optionD,
            correctOption: row.correctOption,
            schoolStage: row.schoolStage,
            explanation: row.explanation,
          ),
        )
        .toList();
  }

  Future<void> _ensureProverbCatalog() async {
    final initialization = _proverbCatalogInitialization;
    if (initialization != null) return initialization;
    final seed = _seedProverbCatalog();
    _proverbCatalogInitialization = seed;
    try {
      await seed;
    } catch (_) {
      _proverbCatalogInitialization = null;
      rethrow;
    }
  }

  Future<void> _seedProverbCatalog() async {
    final decoded = jsonDecode(await _proverbAssetLoader());
    if (decoded is! Map<String, dynamic> ||
        decoded['version'] is! int ||
        decoded['proverbs'] is! List) {
      throw const FormatException(
        'El catálogo local de refranes no es válido.',
      );
    }
    final version = decoded['version'] as int;
    if (version < 1) {
      throw const FormatException('La versión del catálogo no es válida.');
    }
    final questions = (decoded['proverbs'] as List).map((item) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException('Hay un refrán con formato inválido.');
      }
      return ProverbQuestion.fromJson(item);
    }).toList();
    final ids = questions.map((question) => question.id).toSet();
    final lowerCount = questions
        .where((question) => question.schoolStage == 'lower')
        .length;
    final upperCount = questions
        .where((question) => question.schoolStage == 'upper')
        .length;
    if (questions.length != 30 ||
        ids.length != questions.length ||
        lowerCount != 15 ||
        upperCount != 15) {
      throw const FormatException(
        'El catálogo debe tener 30 refranes únicos, 15 por etapa.',
      );
    }

    const catalogId = 'proverbs';
    final metadata = await (_database.select(
      _database.proverbCatalogMetadata,
    )..where((row) => row.catalogId.equals(catalogId))).getSingleOrNull();
    if (metadata?.version == version) return;

    await _database.transaction(() async {
      await _database.delete(_database.proverbs).go();
      await _database.batch((batch) {
        batch.insertAll(
          _database.proverbs,
          questions
              .map(
                (question) => ProverbsCompanion.insert(
                  id: question.id,
                  phraseStart: question.phraseStart,
                  optionA: question.optionA,
                  optionB: question.optionB,
                  optionC: question.optionC,
                  optionD: question.optionD,
                  correctOption: question.correctOption,
                  schoolStage: question.schoolStage,
                  explanation: question.explanation,
                ),
              )
              .toList(),
        );
      });
      await _database
          .into(_database.proverbCatalogMetadata)
          .insertOnConflictUpdate(
            ProverbCatalogMetadataCompanion.insert(
              catalogId: catalogId,
              version: version,
            ),
          );
    });
  }

  Future<void> _ensureQuestionBank() async {
    final initialization = _questionBankInitialization;
    if (initialization != null) return initialization;
    final seed = _seedQuestionBank();
    _questionBankInitialization = seed;
    try {
      await seed;
    } catch (_) {
      _questionBankInitialization = null;
      rethrow;
    }
  }

  Future<void> _seedQuestionBank() async {
    final existing = await _database.select(_database.gameQuestions).get();
    // 274 is the previous catalog, which included legacy proverb entries.
    // Preserve rows already stored on existing installations.
    if (existing.length == 274 || existing.length == 264) return;
    final decoded = jsonDecode(
      await rootBundle.loadString('assets/data/game_question_bank.json'),
    );
    if (decoded is! List) {
      throw const FormatException('El banco local de preguntas no es válido.');
    }
    final questions = decoded
        .map((item) => QuestionBankItem.fromJson(item as Map<String, dynamic>))
        .toList();
    if (questions.length != 264) {
      throw StateError('Se esperaban 264 preguntas del banco general.');
    }
    await _database.transaction(() async {
      for (final question in questions) {
        await _database
            .into(_database.gameQuestions)
            .insertOnConflictUpdate(
              GameQuestionsCompanion.insert(
                id: question.id,
                gameId: question.gameId,
                emotion: question.emotion,
                schoolStage: question.schoolStage,
                prompt: question.prompt,
                correctAnswer: question.correctAnswer,
                incorrectAnswersJson: jsonEncode(question.incorrectAnswers),
                displayOrder: question.displayOrder,
                enabled: Value(question.enabled),
                explanation: Value(question.explanation),
              ),
            );
      }
    });
  }

  Future<void> _saveSelectedPet(int studentId, GameState game) async {
    final pet =
        availablePets[game.avatarIdx.clamp(0, availablePets.length - 1)];
    final catalogPet = await (_database.select(
      _database.pets,
    )..where((row) => row.name.equals(pet.name))).getSingle();
    // El alumno solo tiene una mascota: al cambiarla se borra la anterior.
    await (_database.delete(_database.studentPets)..where(
          (row) =>
              row.studentId.equals(studentId) &
              row.petId.equals(catalogPet.id).not(),
        ))
        .go();
    final current =
        await (_database.select(_database.studentPets)..where(
              (row) =>
                  row.studentId.equals(studentId) &
                  row.petId.equals(catalogPet.id),
            ))
            .getSingleOrNull();
    final mood = game.mascotMood == 'happy'
        ? 'happy'
        : game.mascotMood == 'sad'
        ? 'sad'
        : 'normal';
    if (current == null) {
      await _database
          .into(_database.studentPets)
          .insert(
            StudentPetsCompanion.insert(
              studentId: studentId,
              petId: catalogPet.id,
              customName: Value(game.mascotName),
              level: Value(game.mascotLevel),
              experience: Value(game.experience),
              mood: Value(mood),
              isSelected: const Value(true),
            ),
          );
    } else {
      await (_database.update(
        _database.studentPets,
      )..where((row) => row.id.equals(current.id))).write(
        StudentPetsCompanion(
          customName: Value(game.mascotName),
          level: Value(game.mascotLevel),
          experience: Value(game.experience),
          mood: Value(mood),
          isSelected: const Value(true),
        ),
      );
    }
  }

  Future<void> _saveAccessories(int studentId, GameState game) async {
    await (_database.update(_database.studentAccessories)
          ..where((row) => row.studentId.equals(studentId)))
        .write(const StudentAccessoriesCompanion(isEquipped: Value(false)));
    for (final item in game.ownedAccessories.where(
      (id) => !id.startsWith('bg-'),
    )) {
      final catalog = await (_database.select(
        _database.accessories,
      )..where((row) => row.name.equals(item))).getSingleOrNull();
      if (catalog == null) continue;
      final existing =
          await (_database.select(_database.studentAccessories)..where(
                (row) =>
                    row.studentId.equals(studentId) &
                    row.accessoryId.equals(catalog.id),
              ))
              .getSingleOrNull();
      if (existing == null) {
        await _database
            .into(_database.studentAccessories)
            .insert(
              StudentAccessoriesCompanion.insert(
                studentId: studentId,
                accessoryId: catalog.id,
                isEquipped: Value(game.equippedAccessories.contains(item)),
              ),
            );
      } else {
        await (_database.update(
          _database.studentAccessories,
        )..where((row) => row.id.equals(existing.id))).write(
          StudentAccessoriesCompanion(
            isEquipped: Value(game.equippedAccessories.contains(item)),
          ),
        );
      }
    }
  }

  Future<void> _saveBackgrounds(int studentId, GameState game) async {
    await (_database.update(_database.studentBackgrounds)
          ..where((row) => row.studentId.equals(studentId)))
        .write(const StudentBackgroundsCompanion(isSelected: Value(false)));
    for (final item in game.ownedAccessories.where(
      (id) => id.startsWith('bg-'),
    )) {
      final catalog = await (_database.select(
        _database.backgrounds,
      )..where((row) => row.name.equals(item))).getSingleOrNull();
      if (catalog == null) continue;
      final existing =
          await (_database.select(_database.studentBackgrounds)..where(
                (row) =>
                    row.studentId.equals(studentId) &
                    row.backgroundId.equals(catalog.id),
              ))
              .getSingleOrNull();
      if (existing == null) {
        await _database
            .into(_database.studentBackgrounds)
            .insert(
              StudentBackgroundsCompanion.insert(
                studentId: studentId,
                backgroundId: catalog.id,
                isSelected: Value(game.equippedAccessories.contains(item)),
              ),
            );
      } else {
        await (_database.update(
          _database.studentBackgrounds,
        )..where((row) => row.id.equals(existing.id))).write(
          StudentBackgroundsCompanion(
            isSelected: Value(game.equippedAccessories.contains(item)),
          ),
        );
      }
    }
  }

  Future<void> _ensureCatalogs() async {
    for (var i = 0; i < emotions.length; i++) {
      final emotion = emotions[i];
      final name = emotion.name == 'Enfado' ? 'Furia' : emotion.name;
      final exists = await (_database.select(
        _database.emotions,
      )..where((row) => row.name.equals(name))).getSingleOrNull();
      if (exists == null) {
        await _database
            .into(_database.emotions)
            .insert(
              EmotionsCompanion.insert(
                name: name,
                description: Value(emotion.description),
                imagePath: Value(emotion.imageAsset),
                color: Value(
                  '#${emotion.color.toARGB32().toRadixString(16).padLeft(8, '0')}',
                ),
                displayOrder: i,
              ),
            );
      } else if (exists.imagePath != emotion.imageAsset ||
          exists.name != name ||
          exists.description != emotion.description) {
        await (_database.update(
          _database.emotions,
        )..where((row) => row.id.equals(exists.id))).write(
          EmotionsCompanion(
            name: Value(name),
            description: Value(emotion.description),
            imagePath: Value(emotion.imageAsset),
            color: Value(
              '#${emotion.color.toARGB32().toRadixString(16).padLeft(8, '0')}',
            ),
            displayOrder: Value(i),
          ),
        );
      }
      final catalogEmotion = await (_database.select(
        _database.emotions,
      )..where((row) => row.name.equals(name))).getSingle();
      await _ensurePhrase(
        emotion.tip,
        'emotional_support',
        emotionId: catalogEmotion.id,
        displayOrder: i,
      );
      await _ensurePhrase(
        '¿Qué ha pasado que te hace sentir {emotionName}?',
        'question',
        emotionId: catalogEmotion.id,
        displayOrder: i,
      );
    }
    await _ensurePhrase(
      '¿Qué te ayudaría a sentirte acompañado ahora?',
      'question',
    );
    await _ensurePhrase(
      'Hola, soy {mascotName}. Estoy aquí contigo. ¿Quieres contarme qué ha pasado?',
      'sos',
    );
    const games = <(String, String)>[
      ('Espejo de expresiones', 'Imita caras y emociones'),
      ('Semáforo de calma', 'Para, respira y elige'),
      ('Detective de emociones', 'Descubre cómo se sienten'),
      ('Respiración', 'Respira y encuentra la calma'),
      ('¡Muévete como yo!', 'Imita movimientos divertidos'),
      ('El refranero divertido', 'Completa refranes fáciles'),
      ('Tres en raya', 'Juega con tus emociones'),
      ('Reto emocional', 'Responde preguntas sobre emociones'),
      ('Desbloquea una nueva emoción', 'Un reto diario de reconocimiento'),
      ('Música para ti', 'Sonidos para relajarte'),
      ('Tren de las emociones', 'Memoriza los vagones'),
    ];
    for (final game in games) {
      final exists = await (_database.select(
        _database.games,
      )..where((row) => row.name.equals(game.$1))).getSingleOrNull();
      if (exists == null) {
        await _database
            .into(_database.games)
            .insert(
              GamesCompanion.insert(name: game.$1, description: Value(game.$2)),
            );
      }
    }
    for (final pet in availablePets) {
      final exists = await (_database.select(
        _database.pets,
      )..where((row) => row.name.equals(pet.name))).getSingleOrNull();
      if (exists == null) {
        await _database
            .into(_database.pets)
            .insert(
              PetsCompanion.insert(
                name: pet.name,
                description: Value(pet.description),
                sadImage: Value(pet.sadImageAsset),
                normalImage: Value(pet.normalImageAsset),
                happyImage: Value(pet.happyImageAsset),
                selectionImage: Value(pet.imageAsset),
              ),
            );
      } else {
        await (_database.update(
          _database.pets,
        )..where((row) => row.id.equals(exists.id))).write(
          PetsCompanion(
            description: Value(pet.description),
            sadImage: Value(pet.sadImageAsset),
            normalImage: Value(pet.normalImageAsset),
            happyImage: Value(pet.happyImageAsset),
            selectionImage: Value(pet.imageAsset),
          ),
        );
      }
    }
    for (final item in _accessoryCatalog) {
      final exists = await (_database.select(
        _database.accessories,
      )..where((row) => row.name.equals(item.$1))).getSingleOrNull();
      final imagePath = accessoryIconAsset(item.$1);
      if (exists == null) {
        await _database
            .into(_database.accessories)
            .insert(
              AccessoriesCompanion.insert(
                name: item.$1,
                category: item.$3,
                price: Value(item.$2),
                imagePath: Value(imagePath),
              ),
            );
      } else if (exists.imagePath != imagePath) {
        // Bases de datos creadas antes de tener imágenes de accesorios.
        await (_database.update(_database.accessories)
              ..where((row) => row.id.equals(exists.id)))
            .write(AccessoriesCompanion(imagePath: Value(imagePath)));
      }
    }
    for (final item in _backgroundCatalog) {
      final exists = await (_database.select(
        _database.backgrounds,
      )..where((row) => row.name.equals(item.$1))).getSingleOrNull();
      final imagePath = accessoryIconAsset(item.$1);
      if (exists == null) {
        await _database
            .into(_database.backgrounds)
            .insert(
              BackgroundsCompanion.insert(
                name: item.$1,
                price: Value(item.$2),
                imagePath: Value(imagePath),
              ),
            );
      } else if (exists.imagePath != imagePath) {
        await (_database.update(_database.backgrounds)
              ..where((row) => row.id.equals(exists.id)))
            .write(BackgroundsCompanion(imagePath: Value(imagePath)));
      }
    }
  }

  Future<void> _ensurePhrase(
    String text,
    String category, {
    int? emotionId,
    int displayOrder = 0,
  }) async {
    final exists =
        await (_database.select(_database.appPhrases)..where(
              (row) =>
                  row.phraseText.equals(text) & row.category.equals(category),
            ))
            .getSingleOrNull();
    if (exists == null) {
      await _database
          .into(_database.appPhrases)
          .insert(
            AppPhrasesCompanion.insert(
              phraseText: text,
              category: category,
              emotionId: Value(emotionId),
              displayOrder: Value(displayOrder),
            ),
          );
    }
  }

  static const _accessoryCatalog = <(String, int, String)>[
    ('cap', 8, 'hats'),
    ('crown', 18, 'hats'),
    ('firefighterHat', 24, 'hats'),
    ('pirateHat', 28, 'hats'),
    ('wizardHat', 32, 'hats'),
    ('collar', 7, 'necklaces'),
    ('rainbowCollar', 18, 'necklaces'),
    ('cubanChain', 42, 'necklaces'),
    ('pearlCollar', 35, 'necklaces'),
    ('chain67', 167, 'necklaces'),
    ('christmasScarf', 18, 'necklaces'),
    ('shirt', 15, 'clothing'),
    ('firefighterSuit', 38, 'clothing'),
    ('pirateCoat', 40, 'clothing'),
    ('hoodie', 24, 'clothing'),
    ('pajamas', 20, 'clothing'),
    ('christmasJumper', 34, 'clothing'),
    ('stickers', 6, 'stickers'),
    ('sticker67', 67, 'stickers'),
    ('spaceStickers', 12, 'stickers'),
    ('flowerStickers', 10, 'stickers'),
    ('snowStickers', 14, 'stickers'),
    ('watch', 10, 'decorations'),
    ('digitalWatch', 16, 'decorations'),
    ('sportWatch', 22, 'decorations'),
    ('rainbowWatch', 30, 'decorations'),
    ('glasses', 12, 'decorations'),
    ('sunglasses', 14, 'decorations'),
    ('roundGlasses', 16, 'decorations'),
    ('heartGlasses', 20, 'decorations'),
    ('starGlasses', 24, 'decorations'),
    ('goggles', 28, 'decorations'),
    ('santaHat', 22, 'hats'),
    ('antlers', 26, 'hats'),
  ];
  static const _backgroundCatalog = <(String, int)>[
    ('bg-meadow', 0),
    ('bg-sunset', 8),
    ('bg-city', 12),
    ('bg-forest', 18),
    ('bg-beach', 20),
    ('bg-mountains', 24),
    ('bg-garden', 26),
    ('bg-snow', 34),
    ('bg-underwater', 38),
    ('bg-space', 42),
    ('bg-volcano', 58),
    ('bg-candy', 67),
  ];

  static Set<int> _decodeInts(String json) => (jsonDecode(json) as List)
      .whereType<num>()
      .map((value) => value.toInt())
      .toSet();
  static Set<String> _decodeStrings(String json) =>
      (jsonDecode(json) as List).whereType<String>().toSet();
  static bool _samePersistedPlayer(GameState a, GameState b) =>
      a.playerName == b.playerName &&
      a.avatarIdx == b.avatarIdx &&
      a.mascotName == b.mascotName &&
      a.grade == b.grade &&
      a.stars == b.stars &&
      a.starBalance == b.starBalance &&
      a.experience == b.experience &&
      a.wellbeing == b.wellbeing &&
      a.unlockedEmotions.length == b.unlockedEmotions.length &&
      a.unlockedEmotions.containsAll(b.unlockedEmotions) &&
      a.completedGames.length == b.completedGames.length &&
      a.completedGames.containsAll(b.completedGames) &&
      a.ownedAccessories.length == b.ownedAccessories.length &&
      a.ownedAccessories.containsAll(b.ownedAccessories) &&
      a.equippedAccessories.length == b.equippedAccessories.length &&
      a.equippedAccessories.containsAll(b.equippedAccessories) &&
      a.currentEmotion == b.currentEmotion &&
      a.mascotMood == b.mascotMood &&
      a.rouletteDate == b.rouletteDate;

  static String? _gameNameFor(String id) {
    final normalizedId = id.startsWith('roulette-') ? 'roulette' : id;
    return switch (normalizedId) {
      'mirror' => 'Espejo de expresiones',
      'semaforo' => 'Semáforo de calma',
      'detective' => 'Detective de emociones',
      'lab' => 'Respiración',
      'movement' => '¡Muévete como yo!',
      'proverbs' => 'El refranero divertido',
      'tictactoe' => 'Tres en raya',
      'roulette' => 'Desbloquea una nueva emoción',
      'music' => 'Música para ti',
      'train' => 'Tren de las emociones',
      'challenge' => 'Reto emocional',
      _ => null,
    };
  }
}

abstract interface class LegacyPlayerStore {
  Future<String?> read(String key);
  Future<void> remove(String key);
}

class SharedPreferencesLegacyPlayerStore implements LegacyPlayerStore {
  final SharedPreferencesAsync _preferences = SharedPreferencesAsync();

  @override
  Future<String?> read(String key) => _preferences.getString(key);

  @override
  Future<void> remove(String key) => _preferences.remove(key);
}
