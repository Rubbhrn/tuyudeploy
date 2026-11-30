import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;
import 'package:tuyu/core/database/app_database.dart';
import 'package:tuyu/core/models/game_state.dart';
import 'package:tuyu/core/services/storage_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase database;

  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);
  setUp(() => database = AppDatabase(executor: NativeDatabase.memory()));
  tearDown(() => database.close());

  test('creates all nineteen tables and enables foreign keys', () async {
    final rows = await database
        .customSelect("SELECT name FROM sqlite_master WHERE type = 'table'")
        .get();
    final names = rows.map((row) => row.read<String>('name')).toSet();
    expect(
      names,
      containsAll({
        'students',
        'pets',
        'student_pets',
        'emotions',
        'emotion_records',
        'emotion_answers',
        'games',
        'game_results',
        'accessories',
        'student_accessories',
        'backgrounds',
        'student_backgrounds',
        'student_settings',
        'student_progress',
        'app_phrases',
        'sync_queue',
        'game_questions',
        'proverbs',
        'proverb_catalog_metadata',
      }),
    );
    final foreignKeys = await database
        .customSelect('PRAGMA foreign_keys')
        .getSingle();
    expect(foreignKeys.data['foreign_keys'], 1);
  });

  test(
    'creates pet, background, and star integrity rules on a new install',
    () async {
      final rows = await database.customSelect('''
      SELECT type, name
      FROM sqlite_master
      WHERE name IN (
        'one_selected_pet_per_student',
        'one_selected_background_per_student',
        'nonnegative_student_stars_insert',
        'nonnegative_student_stars_update',
        'nonnegative_student_lifetime_stars_insert',
        'nonnegative_student_lifetime_stars_update'
      )
    ''').get();

      expect(rows.map((row) => row.read<String>('name')).toSet(), {
        'one_selected_pet_per_student',
        'one_selected_background_per_student',
        'nonnegative_student_stars_insert',
        'nonnegative_student_stars_update',
        'nonnegative_student_lifetime_stars_insert',
        'nonnegative_student_lifetime_stars_update',
      });
      expect(rows, hasLength(6));
    },
  );

  test('persists data after closing and reopening the SQLite file', () async {
    final directory = await Directory.systemTemp.createTemp('tuyu-drift-');
    final file = File('${directory.path}${Platform.pathSeparator}tuyu.sqlite');
    final first = AppDatabase(executor: NativeDatabase(file));
    final studentId = await first
        .into(first.students)
        .insert(
          StudentsCompanion.insert(
            name: 'Marta',
            schoolStage: 'upper',
            teacherEmail: const Value('profe@gmail.com'),
          ),
        );
    await first
        .into(first.studentProgress)
        .insert(
          StudentProgressCompanion.insert(
            studentId: studentId,
            stars: const Value(23),
          ),
        );
    await first.close();

    final reopened = AppDatabase(executor: NativeDatabase(file));
    expect(
      (await reopened.select(reopened.students).getSingle()).name,
      'Marta',
    );
    expect(
      (await reopened.select(reopened.students).getSingle()).teacherEmail,
      'profe@gmail.com',
    );
    expect(
      (await reopened.select(reopened.studentProgress).getSingle()).stars,
      23,
    );
    await reopened.close();
    await directory.delete(recursive: true);
  });

  test(
    'enforces one selected pet, catalog references, and nonnegative stars',
    () async {
      final studentId = await database
          .into(database.students)
          .insert(StudentsCompanion.insert(name: 'Alex', schoolStage: 'lower'));
      final petA = await database
          .into(database.pets)
          .insert(PetsCompanion.insert(name: 'Castor'));
      final petB = await database
          .into(database.pets)
          .insert(PetsCompanion.insert(name: 'Koala'));
      await database
          .into(database.studentPets)
          .insert(
            StudentPetsCompanion.insert(
              studentId: studentId,
              petId: petA,
              isSelected: const Value(true),
            ),
          );

      await expectLater(
        database
            .into(database.studentPets)
            .insert(
              StudentPetsCompanion.insert(
                studentId: studentId,
                petId: petB,
                isSelected: const Value(true),
              ),
            ),
        throwsA(anything),
      );
      await expectLater(
        (database.delete(
          database.pets,
        )..where((row) => row.id.equals(petA))).go(),
        throwsA(anything),
      );
      await expectLater(
        database
            .into(database.studentProgress)
            .insert(
              StudentProgressCompanion.insert(
                studentId: studentId,
                stars: const Value(-1),
              ),
            ),
        throwsA(anything),
      );
      await database
          .into(database.studentProgress)
          .insert(
            StudentProgressCompanion.insert(
              studentId: studentId,
              stars: const Value(1),
            ),
          );
      await expectLater(
        (database.update(database.studentProgress)
              ..where((row) => row.studentId.equals(studentId)))
            .write(const StudentProgressCompanion(stars: Value(-1))),
        throwsA(anything),
      );
      await expectLater(
        database
            .into(database.studentProgress)
            .insert(
              StudentProgressCompanion.insert(
                studentId: studentId,
                stars: const Value(0),
                lifetimeStars: const Value(-1),
              ),
            ),
        throwsA(anything),
      );
      await expectLater(
        (database.update(database.studentProgress)
              ..where((row) => row.studentId.equals(studentId)))
            .write(const StudentProgressCompanion(lifetimeStars: Value(-1))),
        throwsA(anything),
      );
      final backgroundA = await database
          .into(database.backgrounds)
          .insert(BackgroundsCompanion.insert(name: 'bg-a'));
      final backgroundB = await database
          .into(database.backgrounds)
          .insert(BackgroundsCompanion.insert(name: 'bg-b'));
      await database
          .into(database.studentBackgrounds)
          .insert(
            StudentBackgroundsCompanion.insert(
              studentId: studentId,
              backgroundId: backgroundA,
              isSelected: const Value(true),
            ),
          );
      await expectLater(
        database
            .into(database.studentBackgrounds)
            .insert(
              StudentBackgroundsCompanion.insert(
                studentId: studentId,
                backgroundId: backgroundB,
                isSelected: const Value(true),
              ),
            ),
        throwsA(anything),
      );
    },
  );

  test('recovers missing version six constraints and is repeatable', () async {
    final directory = await Directory.systemTemp.createTemp(
      'tuyu-drift-constraints-',
    );
    final file = File('${directory.path}${Platform.pathSeparator}tuyu.sqlite');
    final oldDatabase = AppDatabase(executor: NativeDatabase(file));
    final studentId = await oldDatabase
        .into(oldDatabase.students)
        .insert(StudentsCompanion.insert(name: 'Alex', schoolStage: 'lower'));
    final firstPetId = await oldDatabase
        .into(oldDatabase.pets)
        .insert(PetsCompanion.insert(name: 'Castor'));
    final secondPetId = await oldDatabase
        .into(oldDatabase.pets)
        .insert(PetsCompanion.insert(name: 'Koala'));
    final firstBackgroundId = await oldDatabase
        .into(oldDatabase.backgrounds)
        .insert(BackgroundsCompanion.insert(name: 'bg-a'));
    final secondBackgroundId = await oldDatabase
        .into(oldDatabase.backgrounds)
        .insert(BackgroundsCompanion.insert(name: 'bg-b'));

    await oldDatabase
        .into(oldDatabase.studentPets)
        .insert(
          StudentPetsCompanion.insert(
            studentId: studentId,
            petId: firstPetId,
            isSelected: const Value(true),
          ),
        );
    await oldDatabase
        .into(oldDatabase.studentPets)
        .insert(
          StudentPetsCompanion.insert(studentId: studentId, petId: secondPetId),
        );
    await oldDatabase
        .into(oldDatabase.studentBackgrounds)
        .insert(
          StudentBackgroundsCompanion.insert(
            studentId: studentId,
            backgroundId: firstBackgroundId,
            isSelected: const Value(true),
          ),
        );
    await oldDatabase
        .into(oldDatabase.studentBackgrounds)
        .insert(
          StudentBackgroundsCompanion.insert(
            studentId: studentId,
            backgroundId: secondBackgroundId,
          ),
        );
    await oldDatabase
        .into(oldDatabase.studentProgress)
        .insert(
          StudentProgressCompanion.insert(
            studentId: studentId,
            stars: const Value(17),
          ),
        );

    // Model an existing v6 installation without the integrity objects.
    await oldDatabase.customStatement(
      'DROP INDEX one_selected_pet_per_student',
    );
    await oldDatabase.customStatement(
      'DROP INDEX one_selected_background_per_student',
    );
    await oldDatabase.customStatement(
      'DROP TRIGGER nonnegative_student_stars_insert',
    );
    await oldDatabase.customStatement(
      'DROP TRIGGER nonnegative_student_stars_update',
    );
    await oldDatabase.customStatement(
      'DROP TRIGGER nonnegative_student_lifetime_stars_insert',
    );
    await oldDatabase.customStatement(
      'DROP TRIGGER nonnegative_student_lifetime_stars_update',
    );
    await oldDatabase.customStatement('PRAGMA user_version = 6');
    await _expectHistoricalSchema(
      oldDatabase,
      6,
      includeIntegrityObjects: false,
    );
    await oldDatabase.close();

    var upgradedDatabase = AppDatabase(executor: NativeDatabase(file));
    await expectIntegrityConstraints(upgradedDatabase);
    expect(
      await upgradedDatabase.select(upgradedDatabase.students).get(),
      hasLength(1),
    );
    expect(
      await upgradedDatabase.select(upgradedDatabase.studentPets).get(),
      hasLength(2),
    );
    expect(
      await upgradedDatabase.select(upgradedDatabase.studentBackgrounds).get(),
      hasLength(2),
    );
    expect(
      (await upgradedDatabase
              .select(upgradedDatabase.studentProgress)
              .getSingle())
          .stars,
      17,
    );

    await expectLater(
      upgradedDatabase
          .into(upgradedDatabase.studentPets)
          .insert(
            StudentPetsCompanion.insert(
              studentId: studentId,
              petId: secondPetId,
              isSelected: const Value(true),
            ),
          ),
      throwsA(anything),
    );
    await expectLater(
      upgradedDatabase
          .into(upgradedDatabase.studentBackgrounds)
          .insert(
            StudentBackgroundsCompanion.insert(
              studentId: studentId,
              backgroundId: secondBackgroundId,
              isSelected: const Value(true),
            ),
          ),
      throwsA(anything),
    );
    await expectLater(
      (upgradedDatabase.update(upgradedDatabase.studentProgress)
            ..where((row) => row.studentId.equals(studentId)))
          .write(const StudentProgressCompanion(stars: Value(-1))),
      throwsA(anything),
    );

    // Re-run the version 6 -> 7 migration to prove IF NOT EXISTS is safe.
    await upgradedDatabase.customStatement('PRAGMA user_version = 6');
    await upgradedDatabase.close();
    upgradedDatabase = AppDatabase(executor: NativeDatabase(file));
    await expectIntegrityConstraints(upgradedDatabase);
    expect(
      await upgradedDatabase.select(upgradedDatabase.students).get(),
      hasLength(1),
    );
    expect(
      await upgradedDatabase.select(upgradedDatabase.studentPets).get(),
      hasLength(2),
    );
    await upgradedDatabase.close();
    await directory.delete(recursive: true);
  });

  test('reports conflicting data when missing constraints are restored', () async {
    final directory = await Directory.systemTemp.createTemp(
      'tuyu-drift-conflicts-',
    );
    final file = File('${directory.path}${Platform.pathSeparator}tuyu.sqlite');
    final legacy = AppDatabase(executor: NativeDatabase(file));
    final studentId = await legacy
        .into(legacy.students)
        .insert(
          StudentsCompanion.insert(name: 'Conflicted', schoolStage: 'lower'),
        );
    final petIds = <int>[];
    for (final name in ['First', 'Second']) {
      petIds.add(
        await legacy.into(legacy.pets).insert(PetsCompanion.insert(name: name)),
      );
    }
    final backgroundIds = <int>[];
    for (final name in ['First background', 'Second background']) {
      backgroundIds.add(
        await legacy
            .into(legacy.backgrounds)
            .insert(BackgroundsCompanion.insert(name: name)),
      );
    }
    await legacy.customStatement('DROP INDEX one_selected_pet_per_student');
    await legacy.customStatement(
      'DROP INDEX one_selected_background_per_student',
    );
    await legacy.customStatement(
      'DROP TRIGGER nonnegative_student_stars_insert',
    );
    await legacy.customStatement(
      'DROP TRIGGER nonnegative_student_stars_update',
    );
    await legacy.customStatement(
      'DROP TRIGGER nonnegative_student_lifetime_stars_insert',
    );
    await legacy.customStatement(
      'DROP TRIGGER nonnegative_student_lifetime_stars_update',
    );
    for (final petId in petIds) {
      await legacy
          .into(legacy.studentPets)
          .insert(
            StudentPetsCompanion.insert(
              studentId: studentId,
              petId: petId,
              isSelected: const Value(true),
            ),
          );
    }
    for (final backgroundId in backgroundIds) {
      await legacy
          .into(legacy.studentBackgrounds)
          .insert(
            StudentBackgroundsCompanion.insert(
              studentId: studentId,
              backgroundId: backgroundId,
              isSelected: const Value(true),
            ),
          );
    }
    await legacy
        .into(legacy.studentProgress)
        .insert(
          StudentProgressCompanion.insert(
            studentId: studentId,
            stars: const Value(-4),
          ),
        );
    await legacy.customStatement('PRAGMA user_version = 7');
    await _expectHistoricalSchema(legacy, 7, includeIntegrityObjects: false);
    await legacy.close();

    final upgrading = AppDatabase(executor: NativeDatabase(file));
    await expectLater(
      upgrading.customSelect('SELECT 1').getSingle(),
      throwsA(isA<StateError>()),
    );
    await upgrading.close();

    final raw = sqlite.sqlite3.open(file.path);
    expect(
      raw
          .select(
            'SELECT COUNT(*) AS count FROM student_pets WHERE is_selected = 1',
          )
          .single['count'],
      2,
    );
    expect(
      raw
          .select(
            'SELECT COUNT(*) AS count FROM student_backgrounds WHERE is_selected = 1',
          )
          .single['count'],
      2,
    );
    expect(
      raw.select('SELECT stars FROM student_progress').single['stars'],
      -4,
    );
    raw.close();
    await directory.delete(recursive: true);
  });

  test(
    'refuses v7 migration with negative lifetime stars and preserves the value',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'tuyu-negative-lifetime-',
      );
      final file = File(
        '${directory.path}${Platform.pathSeparator}tuyu.sqlite',
      );
      final old = AppDatabase(executor: NativeDatabase(file));
      final studentId = await old
          .into(old.students)
          .insert(
            StudentsCompanion.insert(name: 'Legacy', schoolStage: 'lower'),
          );
      await old
          .into(old.studentProgress)
          .insert(
            StudentProgressCompanion.insert(
              studentId: studentId,
              lifetimeStars: const Value(24),
            ),
          );
      await old.customStatement(
        'DROP TRIGGER nonnegative_student_lifetime_stars_insert',
      );
      await old.customStatement(
        'DROP TRIGGER nonnegative_student_lifetime_stars_update',
      );
      await old.customStatement(
        'UPDATE student_progress SET lifetime_stars = -6',
      );
      await old.customStatement('PRAGMA user_version = 7');
      await old.close();

      final upgrading = AppDatabase(executor: NativeDatabase(file));
      await expectLater(
        upgrading.customSelect('SELECT 1').getSingle(),
        throwsA(isA<StateError>()),
      );
      await upgrading.close();
      final raw = sqlite.sqlite3.open(file.path);
      expect(
        raw
            .select('SELECT lifetime_stars FROM student_progress')
            .single['lifetime_stars'],
        -6,
      );
      raw.close();
      await directory.delete(recursive: true);
    },
  );

  for (final version in [1, 2, 3, 4, 5, 6, 7]) {
    test('upgrades a representative version $version database', () async {
      final directory = await Directory.systemTemp.createTemp(
        'tuyu-drift-v$version-',
      );
      final file = File(
        '${directory.path}${Platform.pathSeparator}tuyu.sqlite',
      );
      final seedDatabase = AppDatabase(executor: NativeDatabase(file));
      final studentId = await seedDatabase
          .into(seedDatabase.students)
          .insert(
            StudentsCompanion.insert(
              name: 'Legacy v$version',
              schoolStage: 'lower',
            ),
          );
      final petId = await seedDatabase
          .into(seedDatabase.pets)
          .insert(PetsCompanion.insert(name: 'Legacy pet'));
      final backgroundId = await seedDatabase
          .into(seedDatabase.backgrounds)
          .insert(BackgroundsCompanion.insert(name: 'Legacy background'));
      await seedDatabase
          .into(seedDatabase.studentPets)
          .insert(
            StudentPetsCompanion.insert(
              studentId: studentId,
              petId: petId,
              isSelected: const Value(true),
            ),
          );
      await seedDatabase
          .into(seedDatabase.studentBackgrounds)
          .insert(
            StudentBackgroundsCompanion.insert(
              studentId: studentId,
              backgroundId: backgroundId,
              isSelected: const Value(true),
            ),
          );
      await seedDatabase
          .into(seedDatabase.studentProgress)
          .insert(
            StudentProgressCompanion.insert(
              studentId: studentId,
              stars: const Value(31),
              lifetimeStars: const Value(47),
            ),
          );
      if (version >= 3) {
        await seedDatabase
            .into(seedDatabase.syncQueue)
            .insert(
              SyncQueueCompanion.insert(
                eventId: 'legacy-event-v$version',
                localStudentId: studentId,
                eventType: 'game_completed',
                sourceRecordId: 41,
              ),
            );
      }
      if (version >= 5) {
        await seedDatabase
            .into(seedDatabase.gameQuestions)
            .insert(
              GameQuestionsCompanion.insert(
                id: 'legacy-question-v$version',
                gameId: 'memory',
                emotion: 'happy',
                schoolStage: 'lower',
                prompt: 'Legacy prompt',
                correctAnswer: 'A',
                incorrectAnswersJson: '["B"]',
                displayOrder: 0,
              ),
            );
      }
      if (version >= 6) {
        await seedDatabase
            .into(seedDatabase.proverbs)
            .insert(
              ProverbsCompanion.insert(
                id: 'legacy-proverb-v$version',
                phraseStart: 'A quien madruga',
                optionA: 'Dios le ayuda',
                optionB: 'le va mejor',
                optionC: 'tiene sueño',
                optionD: 'llega pronto',
                correctOption: 'A',
                schoolStage: 'lower',
                explanation: 'Legacy proverb',
              ),
            );
        await seedDatabase
            .into(seedDatabase.proverbCatalogMetadata)
            .insert(
              ProverbCatalogMetadataCompanion.insert(
                catalogId: 'legacy-catalog-v$version',
                version: 3,
              ),
            );
      }

      await _downgradeFixtureToVersion(seedDatabase, version);
      await _expectHistoricalSchema(seedDatabase, version);
      await seedDatabase.close();

      final upgraded = AppDatabase(executor: NativeDatabase(file));
      expect(
        (await upgraded.customSelect('PRAGMA user_version').getSingle())
            .data['user_version'],
        8,
      );
      await expectIntegrityConstraints(upgraded);
      expect(
        (await upgraded.select(upgraded.students).getSingle()).name,
        'Legacy v$version',
      );
      expect(await upgraded.select(upgraded.studentPets).get(), hasLength(1));
      expect(
        await upgraded.select(upgraded.studentBackgrounds).get(),
        hasLength(1),
      );
      expect(
        (await upgraded.select(upgraded.studentProgress).getSingle()).stars,
        31,
      );
      expect(
        (await upgraded.select(upgraded.studentProgress).getSingle())
            .lifetimeStars,
        47,
      );
      if (version >= 3) {
        expect(
          (await upgraded.select(upgraded.syncQueue).getSingle()).eventId,
          'legacy-event-v$version',
        );
      }
      if (version >= 5) {
        expect(
          (await upgraded.select(upgraded.gameQuestions).getSingle()).id,
          'legacy-question-v$version',
        );
      }
      if (version >= 6) {
        expect(
          (await upgraded.select(upgraded.proverbs).getSingle()).id,
          'legacy-proverb-v$version',
        );
        expect(
          (await upgraded.select(upgraded.proverbCatalogMetadata).getSingle())
              .version,
          3,
        );
      }

      final otherPetId = await upgraded
          .into(upgraded.pets)
          .insert(PetsCompanion.insert(name: 'Second pet'));
      await expectLater(
        upgraded
            .into(upgraded.studentPets)
            .insert(
              StudentPetsCompanion.insert(
                studentId: studentId,
                petId: otherPetId,
                isSelected: const Value(true),
              ),
            ),
        throwsA(anything),
      );
      final otherBackgroundId = await upgraded
          .into(upgraded.backgrounds)
          .insert(BackgroundsCompanion.insert(name: 'Second background'));
      await expectLater(
        upgraded
            .into(upgraded.studentBackgrounds)
            .insert(
              StudentBackgroundsCompanion.insert(
                studentId: studentId,
                backgroundId: otherBackgroundId,
                isSelected: const Value(true),
              ),
            ),
        throwsA(anything),
      );
      await expectLater(
        (upgraded.update(upgraded.studentProgress)
              ..where((row) => row.studentId.equals(studentId)))
            .write(const StudentProgressCompanion(stars: Value(-1))),
        throwsA(anything),
      );
      await upgraded.close();
      await directory.delete(recursive: true);
    });
  }

  test('GameState clamps negative counters from construction, assignment, and JSON', () {
    final game = GameState(
      playerName: 'Alex',
      avatarIdx: 0,
      mascotName: 'Bruno',
      grade: 'lower',
      stars: -3,
      starBalance: -8,
    );
    expect(game.stars, 0);
    expect(game.starBalance, 0);
    game
      ..stars = -2
      ..starBalance = -9;
    expect(game.stars, 0);
    expect(game.starBalance, 0);

    final restored = GameState.fromJson({
      'playerName': 'Legacy',
      'stars': -17,
      'starBalance': -4,
    });
    expect(restored.stars, 0);
    expect(restored.starBalance, 0);
    expect(
      GameState.fromJson({...restored.toJson(), 'stars': 0, 'starBalance': 6})
          .stars,
      0,
    );
    expect(
      GameState.fromJson({...restored.toJson(), 'stars': 3, 'starBalance': 6})
          .starBalance,
      6,
    );
  });

  test('normalizes negative counters while migrating a legacy SharedPreferences profile', () async {
    final legacyStore = _MemoryLegacyPlayerStore(
      jsonEncode({
        'playerName': 'Legacy',
        'avatarIdx': 0,
        'mascotName': 'Bruno',
        'grade': 'lower',
        'stars': -12,
        'starBalance': -5,
      }),
    );
    final restored = await StorageService(
      database: database,
      legacyStore: legacyStore,
    ).loadPlayer();
    expect(restored!.stars, 0);
    expect(restored.starBalance, 0);
    final progress = await database
        .select(database.studentProgress)
        .getSingle();
    expect(progress.lifetimeStars, 0);
    expect(progress.stars, 0);
    expect(legacyStore.value, equals(null));
  });

  test('nonnegative counters preserve existing reward calculations', () {
    final game = GameState(
      playerName: 'Rewards',
      avatarIdx: 0,
      mascotName: 'Bruno',
      grade: 'lower',
      stars: 12,
      starBalance: 12,
    );
    game.addReward(3, 'memory', xp: 15);
    expect(game.stars, 15);
    expect(game.starBalance, 15);
    expect(game.experience, 15);
    game.addReward(8, 'memory', xp: 40);
    expect(game.stars, 15);
    expect(game.starBalance, 15);
    expect(game.experience, 15);
    game.addReward(2, 'memory', xp: 10, repeatable: true);
    expect(game.stars, 17);
    expect(game.starBalance, 17);
    expect(game.experience, 25);
  });

  test(
    'stores player progress, activity results, emotion answers, and purchases',
    () async {
      final repository = StorageService(database: database);
      final game = GameState(
        playerName: 'Alex',
        avatarIdx: 0,
        mascotName: 'Brunito',
        grade: 'lower',
        teacherEmail: 'profesor@gmail.com',
        stars: 19,
        starBalance: 9,
        experience: 45,
        wellbeing: 51,
        unlockedEmotions: {1, 4},
        completedGames: {'mirror'},
        ownedAccessories: {'cap', 'bg-meadow'},
        equippedAccessories: {'cap', 'bg-meadow'},
      )..currentEmotion = 1;

      await repository.savePlayer(game);
      final student = await database.select(database.students).getSingle();
      final progress = await database
          .select(database.studentProgress)
          .getSingle();
      final selectedPet = await database
          .select(database.studentPets)
          .getSingle();
      expect(progress.stars, 9);
      expect(progress.totalExperience, 45);
      expect(progress.lifetimeStars, 19);
      expect(selectedPet.customName, 'Brunito');
      expect(selectedPet.experience, 45);
      expect(selectedPet.isSelected, isTrue);
      expect(student.teacherEmail, equals('profesor@gmail.com'));
      expect(
        await database
            .select(database.studentAccessories)
            .get()
            .then((rows) => rows.length),
        1,
      );
      expect(
        await database
            .select(database.studentBackgrounds)
            .get()
            .then((rows) => rows.length),
        1,
      );
      expect(
        await database.select(database.games).get().then((rows) => rows.length),
        11,
      );
      expect(
        await database
            .select(database.emotions)
            .get()
            .then((rows) => rows.length),
        9,
      );
      expect(
        await database
            .select(database.appPhrases)
            .get()
            .then((rows) => rows.length),
        greaterThan(0),
      );
      await repository.saveSetting('Alto contraste', true);
      expect((await repository.loadSettings())['Alto contraste'], isTrue);

      await repository.persistActivity(
        game,
        'mirror',
        starsEarned: 3,
        experienceEarned: 15,
      );
      await repository.persistEmotionRecord(
        game,
        1,
        answers: [('¿Qué ha pasado?', 'Algo en el cole')],
        notes: 'Quiero contarlo',
        stickers: [0, 4],
      );
      expect(
        await database
            .select(database.gameResults)
            .get()
            .then((rows) => rows.length),
        1,
      );
      final records = await database.select(database.emotionRecords).get();
      expect(records.single.notes, 'Quiero contarlo');
      expect(
        await database
            .select(database.emotionAnswers)
            .get()
            .then((rows) => rows.single.answer),
        'Algo en el cole',
      );
    },
  );

  test('restores the complete player after reopening the database', () async {
    final directory = await Directory.systemTemp.createTemp('tuyu-session-');
    final file = File('${directory.path}${Platform.pathSeparator}tuyu.sqlite');
    final firstDatabase = AppDatabase(executor: NativeDatabase(file));
    final firstRepository = StorageService(database: firstDatabase);
    final game = GameState(
      playerName: 'Nora',
      avatarIdx: 3,
      mascotName: 'Luna',
      grade: 'upper',
      teacherCode: '',
      stars: 48,
      starBalance: 28,
      experience: 137,
      wellbeing: 72,
      ownedAccessories: {'crown', 'bg-sunset'},
      equippedAccessories: {'crown', 'bg-sunset'},
    )..currentEmotion = 2;
    await firstRepository.savePlayer(game);
    await firstDatabase.close();

    final reopenedDatabase = AppDatabase(executor: NativeDatabase(file));
    final restored = await StorageService(
      database: reopenedDatabase,
      legacyStore: _MemoryLegacyPlayerStore(null),
    ).loadPlayer();

    expect(restored != null, isTrue);
    expect(restored!.playerName, 'Nora');
    expect(restored.avatarIdx, 3);
    expect(restored.mascotName, 'Luna');
    expect(restored.grade, 'upper');
    expect(restored.experience, 137);
    expect(restored.level, 3);
    expect(restored.stars, 48);
    expect(restored.starBalance, 28);
    expect(restored.ownedAccessories, {'crown', 'bg-sunset'});
    expect(restored.equippedAccessories, {'crown', 'bg-sunset'});
    await reopenedDatabase.close();
    await directory.delete(recursive: true);
  });

  test('migrates the legacy profile and removes it only after a successful read-back', () async {
    final game =
        GameState(
            playerName: 'Lucía',
            avatarIdx: 2,
            mascotName: 'Zorrito',
            grade: 'upper',
            teacherCode: 'CLASS-SECRET',
            stars: 41,
            starBalance: 17,
            experience: 72,
            wellbeing: 66,
            unlockedEmotions: {0, 3, 8},
            completedGames: {'mirror', 'train'},
            ownedAccessories: {'crown', 'bg-sunset'},
            equippedAccessories: {'crown', 'bg-sunset'},
          )
          ..currentEmotion = 3
          ..mascotMood = 'worried'
          ..rouletteDate = '2026-11-06';
    final payload = {...game.toJson(), 'teacherCode': game.teacherCode};
    final legacyStore = _MemoryLegacyPlayerStore(jsonEncode(payload));
    final repository = StorageService(
      database: database,
      legacyStore: legacyStore,
    );

    final restored = await repository.loadPlayer();

    expect(restored != null, isTrue);
    expect(restored!.playerName, 'Lucía');
    expect(restored.avatarIdx, 2);
    expect(restored.mascotName, 'Zorrito');
    expect(restored.stars, 41);
    expect(restored.starBalance, 17);
    expect(restored.experience, 72);
    expect(restored.wellbeing, 66);
    expect(restored.unlockedEmotions, {0, 3, 8});
    expect(restored.completedGames, {'mirror', 'train'});
    expect(restored.ownedAccessories, {'crown', 'bg-sunset'});
    expect(restored.equippedAccessories, {'crown', 'bg-sunset'});
    expect(restored.currentEmotion, 3);
    expect(restored.mascotMood, 'worried');
    expect(restored.rouletteDate, '2026-11-06');
    expect(restored.teacherEmail, isEmpty);
    expect(legacyStore.value, equals(null));
    expect(
      (await database.select(database.students).getSingle()).teacherEmail,
      equals(''),
    );
  });

  test('changing the pet replaces the student_pets row', () async {
    final repository = StorageService(
      database: database,
      legacyStore: _MemoryLegacyPlayerStore(null),
    );
    final game = GameState(
      playerName: 'Alex',
      avatarIdx: 0,
      mascotName: 'Brunito',
      grade: 'lower',
      starBalance: 150,
    );
    await repository.savePlayer(game);

    game
      ..starBalance -= 100
      ..avatarIdx = 2
      ..mascotName = 'Zorro';
    await repository.savePlayer(game);

    final rows = await database.select(database.studentPets).get();
    expect(rows, hasLength(1));
    final pet = await (database.select(
      database.pets,
    )..where((row) => row.id.equals(rows.single.petId))).getSingle();
    expect(pet.name, 'Zorro');
    expect(rows.single.isSelected, isTrue);
    expect(rows.single.customName, 'Zorro');
    expect(
      (await database.select(database.studentProgress).getSingle()).stars,
      50,
    );
    final restored = await repository.loadPlayer();
    expect(restored!.avatarIdx, 2);
  });
}

class _MemoryLegacyPlayerStore implements LegacyPlayerStore {
  _MemoryLegacyPlayerStore(this.value);

  String? value;

  @override
  Future<String?> read(String key) async => value;

  @override
  Future<void> remove(String key) async => value = null;
}

Future<void> _downgradeFixtureToVersion(
  AppDatabase database,
  int version,
) async {
  // These fixtures start from the current schema, then remove only schema
  // elements introduced after the requested historical version. Reopening
  // with AppDatabase below runs Drift's real onUpgrade chain from that version.
  if (version < 3) {
    await database.customStatement('DROP INDEX unique_students_remote_id');
    await database.customStatement('DROP INDEX unique_students_auth_user_id');
    await database.customStatement(
      'ALTER TABLE students DROP COLUMN remote_auth_user_id',
    );
    await database.customStatement(
      'ALTER TABLE students DROP COLUMN remote_student_id',
    );
    await database.customStatement('DROP TABLE sync_queue');
  }
  if (version < 8) {
    await database.customStatement(
      'DROP TRIGGER nonnegative_student_lifetime_stars_insert',
    );
    await database.customStatement(
      'DROP TRIGGER nonnegative_student_lifetime_stars_update',
    );
  }
  if (version < 2) {
    await database.customStatement(
      'ALTER TABLE pets DROP COLUMN selection_image',
    );
  }
  if (version < 4) {
    await database.customStatement(
      'ALTER TABLE game_results DROP COLUMN result_data',
    );
  }
  if (version < 5) await database.customStatement('DROP TABLE game_questions');
  if (version < 6) {
    await database.customStatement('DROP TABLE proverbs');
    await database.customStatement('DROP TABLE proverb_catalog_metadata');
  }
  await database.customStatement('PRAGMA user_version = $version');
}

Future<void> _expectHistoricalSchema(
  AppDatabase database,
  int version, {
  bool includeIntegrityObjects = true,
}) async {
  final versionRow = await database
      .customSelect('PRAGMA user_version')
      .getSingle();
  expect(versionRow.data['user_version'], version);

  const baseTables = {
    'students',
    'pets',
    'student_pets',
    'emotions',
    'emotion_records',
    'emotion_answers',
    'games',
    'game_results',
    'accessories',
    'student_accessories',
    'backgrounds',
    'student_backgrounds',
    'student_settings',
    'student_progress',
    'app_phrases',
  };
  final expectedTables = {
    ...baseTables,
    if (version >= 3) 'sync_queue',
    if (version >= 5) 'game_questions',
    if (version >= 6) ...{'proverbs', 'proverb_catalog_metadata'},
  };
  final tableRows = await database.customSelect('''
    SELECT name FROM sqlite_master
    WHERE type = 'table' AND name NOT LIKE 'sqlite_%'
  ''').get();
  expect(
    tableRows.map((row) => row.read<String>('name')).toSet(),
    expectedTables,
  );

  Future<Set<String>> columns(String table) async {
    final rows = await database.customSelect('PRAGMA table_info($table)').get();
    return rows.map((row) => row.read<String>('name')).toSet();
  }

  expect(await columns('students'), {
    'id',
    'name',
    'school_stage',
    'teacher_email',
    'created_at',
    if (version >= 3) ...{'remote_student_id', 'remote_auth_user_id'},
  });
  expect(await columns('pets'), {
    'id',
    'name',
    'description',
    'sad_image',
    'normal_image',
    'happy_image',
    'is_available',
    if (version >= 2) 'selection_image',
  });
  expect(await columns('game_results'), {
    'id',
    'student_id',
    'game_id',
    'score',
    'stars_earned',
    'experience_earned',
    'completed_at',
    if (version >= 4) 'result_data',
  });
  const unchangedTableColumns = <String, Set<String>>{
    'student_pets': {
      'id',
      'student_id',
      'pet_id',
      'custom_name',
      'level',
      'experience',
      'mood',
      'is_selected',
      'acquired_at',
    },
    'emotions': {
      'id',
      'name',
      'description',
      'image_path',
      'color',
      'display_order',
    },
    'emotion_records': {
      'id',
      'student_id',
      'emotion_id',
      'record_date',
      'notes',
      'stickers',
    },
    'emotion_answers': {
      'id',
      'emotion_record_id',
      'question',
      'answer',
      'answer_order',
    },
    'games': {'id', 'name', 'description', 'image_path', 'is_available'},
    'accessories': {
      'id',
      'name',
      'description',
      'image_path',
      'category',
      'price',
      'is_available',
    },
    'student_accessories': {
      'id',
      'student_id',
      'accessory_id',
      'is_equipped',
      'purchased_at',
    },
    'backgrounds': {
      'id',
      'name',
      'description',
      'image_path',
      'price',
      'is_available',
    },
    'student_backgrounds': {
      'id',
      'student_id',
      'background_id',
      'is_selected',
      'purchased_at',
    },
    'student_settings': {
      'id',
      'student_id',
      'sound_enabled',
      'music_enabled',
      'text_size',
      'animations_enabled',
      'high_contrast',
    },
    'student_progress': {
      'id',
      'student_id',
      'stars',
      'total_experience',
      'updated_at',
      'lifetime_stars',
      'wellbeing',
      'current_emotion_index',
      'mascot_mood',
      'roulette_date',
      'completed_game_ids',
      'unlocked_emotion_indices',
    },
    'app_phrases': {
      'id',
      'text',
      'category',
      'emotion_id',
      'school_stage',
      'language',
      'is_active',
      'display_order',
    },
  };
  for (final entry in unchangedTableColumns.entries) {
    expect(await columns(entry.key), entry.value, reason: entry.key);
  }
  if (version >= 3) {
    expect(await columns('sync_queue'), {
      'event_id',
      'local_student_id',
      'event_type',
      'source_record_id',
      'enqueued_at',
      'attempt_count',
      'next_attempt_at',
      'last_error_code',
    });
  }
  if (version >= 5) {
    expect(await columns('game_questions'), {
      'id',
      'game_id',
      'emotion',
      'school_stage',
      'prompt',
      'correct_answer',
      'incorrect_answers_json',
      'display_order',
      'enabled',
      'explanation',
    });
  }
  if (version >= 6) {
    expect(await columns('proverbs'), {
      'id',
      'phrase_start',
      'option_a',
      'option_b',
      'option_c',
      'option_d',
      'correct_option',
      'school_stage',
      'explanation',
    });
    expect(await columns('proverb_catalog_metadata'), {
      'catalog_id',
      'version',
    });
  }

  final objectRows = await database.customSelect('''
    SELECT type, name FROM sqlite_master
    WHERE name NOT LIKE 'sqlite_%' AND type IN ('index', 'trigger')
  ''').get();
  final expectedObjects = {
    if (includeIntegrityObjects) ...{
      'one_selected_pet_per_student',
      'one_selected_background_per_student',
      'nonnegative_student_stars_insert',
      'nonnegative_student_stars_update',
      if (version >= 8) 'nonnegative_student_lifetime_stars_insert',
      if (version >= 8) 'nonnegative_student_lifetime_stars_update',
    },
    if (version >= 3) ...{
      'unique_students_remote_id',
      'unique_students_auth_user_id',
    },
  };
  expect(
    objectRows.map((row) => row.read<String>('name')).toSet(),
    expectedObjects,
  );
}

Future<void> expectIntegrityConstraints(AppDatabase database) async {
  final rows = await database.customSelect('''
    SELECT name
    FROM sqlite_master
    WHERE name IN (
      'one_selected_pet_per_student',
      'one_selected_background_per_student',
      'nonnegative_student_stars_insert',
      'nonnegative_student_stars_update',
      'nonnegative_student_lifetime_stars_insert',
      'nonnegative_student_lifetime_stars_update'
    )
  ''').get();

  expect(rows.map((row) => row.read<String>('name')).toSet(), {
    'one_selected_pet_per_student',
    'one_selected_background_per_student',
    'nonnegative_student_stars_insert',
    'nonnegative_student_stars_update',
    'nonnegative_student_lifetime_stars_insert',
    'nonnegative_student_lifetime_stars_update',
  });
  expect(rows, hasLength(6));
}
