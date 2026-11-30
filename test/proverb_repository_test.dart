import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuyu/core/database/app_database.dart';
import 'package:tuyu/core/models/proverb_question.dart';
import 'package:tuyu/core/services/storage_service.dart';
import 'package:tuyu/features/games/proverb_question_bank.dart';

void main() {
  test('proverb answers stay in A to D order with the right text attached', () {
    const question = ProverbQuestion(
      id: 'ordered',
      phraseStart: 'A quien madruga',
      optionA: 'Dios le ayuda',
      optionB: 'le entra sueño',
      optionC: 'se le hace tarde',
      optionD: 'no encuentra café',
      correctOption: 'A',
      schoolStage: 'lower',
      explanation: 'Refrán de ejemplo.',
    );

    final choices = proverbChoicesInDisplayOrder(question);
    expect(choices.map((choice) => choice.$1), ['A', 'B', 'C', 'D']);
    expect(choices.map((choice) => choice.$2), [
      question.optionA,
      question.optionB,
      question.optionC,
      question.optionD,
    ]);
    final correctIndex = choices.indexWhere(
      (choice) => choice.$1 == question.correctOption,
    );
    expect(choices[correctIndex].$2, question.correctAnswer);
  });

  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'asset has thirty valid, unique proverbs split evenly by stage',
    () async {
      final catalog = jsonDecode(
        await rootBundle.loadString('assets/data/proverbs.json'),
      ) as Map<String, dynamic>;
      final questions = (catalog['proverbs'] as List)
          .map((row) => ProverbQuestion.fromJson(row as Map<String, dynamic>))
          .toList();

      expect(catalog['version'], greaterThan(0));
      expect(questions, hasLength(30));
      expect(questions.map((question) => question.id).toSet(), hasLength(30));
      expect(
        questions.where((question) => question.schoolStage == 'lower'),
        hasLength(15),
      );
      expect(
        questions.where((question) => question.schoolStage == 'upper'),
        hasLength(15),
      );
      for (final question in questions) {
        expect(question.phraseStart.trim(), isNotEmpty);
        expect(question.explanation.trim(), isNotEmpty);
        expect(question.choices, hasLength(4));
        expect(
          question.choices.map((choice) => choice.$2).toSet(),
          hasLength(4),
        );
        expect(const {'A', 'B', 'C', 'D'}, contains(question.correctOption));
        expect(question.correctAnswer, isNotEmpty);
      }
      expect(
        questions.map((question) => question.phraseStart).toSet(),
        hasLength(30),
      );
    },
  );

  test(
    'selection returns ten distinct questions from the requested stage',
    () async {
      final database = AppDatabase(executor: NativeDatabase.memory());
      addTearDown(database.close);
      final storage = StorageService(database: database);

      final lower = await storage.loadProverbs(schoolStage: 'lower');
      final upper = await storage.loadProverbs(schoolStage: 'upper');
      final session = selectRandomProverbs(lower, count: 10);

      expect(lower, hasLength(15));
      expect(upper, hasLength(15));
      expect(session, hasLength(10));
      expect(session.map((question) => question.id).toSet(), hasLength(10));
      expect(
        session.every((question) => question.schoolStage == 'lower'),
        isTrue,
      );
    },
  );

  test(
    'new catalog version replaces rows even when count remains thirty',
    () async {
      final database = AppDatabase(executor: NativeDatabase.memory());
      addTearDown(database.close);
      final source = jsonDecode(
        await rootBundle.loadString('assets/data/proverbs.json'),
      ) as Map<String, dynamic>;
      final rows = (source['proverbs'] as List)
          .map((row) => Map<String, dynamic>.from(row as Map))
          .toList();
      final first = jsonEncode({'version': 1, 'proverbs': rows});
      final firstStorage = StorageService(
        database: database,
        proverbAssetLoader: () async => first,
      );
      await firstStorage.loadProverbs(schoolStage: 'lower');

      rows[0]['id'] = 'lower-01-revised';
      rows[0]['explanation'] = 'Explicación revisada del refrán.';
      final second = jsonEncode({'version': 2, 'proverbs': rows});
      final secondStorage = StorageService(
        database: database,
        proverbAssetLoader: () async => second,
      );
      final updated = await secondStorage.loadProverbs(schoolStage: 'lower');
      final allRows = await database.select(database.proverbs).get();

      expect(updated, hasLength(15));
      expect(
        updated.any((question) => question.id == 'lower-01-revised'),
        isTrue,
      );
      expect(updated.any((question) => question.id == 'lower-01'), isFalse);
      expect(allRows, hasLength(30));
      expect(
        (await database.select(database.proverbCatalogMetadata).getSingle())
            .version,
        2,
      );
    },
  );

  test(
    'version six migration preserves existing student and question rows',
    () async {
      final directory = await Directory.systemTemp.createTemp('tuyu-proverbs-');
      addTearDown(() => directory.delete(recursive: true));
      final file = File(
        '${directory.path}${Platform.pathSeparator}tuyu.sqlite',
      );
      final versionFive = AppDatabase(executor: NativeDatabase(file));
      await versionFive
          .into(versionFive.students)
          .insert(
            StudentsCompanion.insert(name: 'Marta', schoolStage: 'upper'),
          );
      await versionFive
          .into(versionFive.gameQuestions)
          .insert(
            GameQuestionsCompanion.insert(
              id: 'existing-question',
              gameId: 'mirror',
              emotion: 'Alegría',
              schoolStage: 'all',
              prompt: 'Pregunta previa',
              correctAnswer: 'Alegría',
              incorrectAnswersJson: '["Tristeza","Miedo","Asco"]',
              displayOrder: 0,
            ),
          );
      await versionFive
          .into(versionFive.gameQuestions)
          .insert(
            GameQuestionsCompanion.insert(
              id: 'legacy-proverb',
              gameId: 'proverbs',
              emotion: '—',
              schoolStage: 'lower',
              prompt: 'Refrán anterior',
              correctAnswer: 'Respuesta anterior',
              incorrectAnswersJson: '["Opción 1","Opción 2","Opción 3"]',
              displayOrder: 0,
            ),
          );
      await versionFive.customStatement('DROP TABLE proverb_catalog_metadata');
      await versionFive.customStatement('DROP TABLE proverbs');
      await versionFive.customStatement('PRAGMA user_version = 5');
      await versionFive.close();

      final migrated = AppDatabase(executor: NativeDatabase(file));
      addTearDown(migrated.close);
      expect(
        (await migrated.select(migrated.students).getSingle()).name,
        'Marta',
      );
      final retainedQuestions = await migrated
          .select(migrated.gameQuestions)
          .get();
      expect(retainedQuestions.map((question) => question.id), [
        'existing-question',
        'legacy-proverb',
      ]);
      expect(await migrated.select(migrated.proverbs).get(), isEmpty);
      expect(
        await migrated.select(migrated.proverbCatalogMetadata).get(),
        isEmpty,
      );
    },
  );

  test('catalog can be loaded locally without a Supabase client', () async {
    final database = AppDatabase(executor: NativeDatabase.memory());
    addTearDown(database.close);
    final storage = StorageService(database: database);

    final questions = await storage.loadProverbs(schoolStage: 'upper');

    expect(questions, hasLength(15));
    expect(
      questions.every((question) => question.schoolStage == 'upper'),
      isTrue,
    );
  });

  test(
    'new catalog keeps proverbs out of the general question table',
    () async {
      final database = AppDatabase(executor: NativeDatabase.memory());
      addTearDown(database.close);
      final storage = StorageService(database: database);

      expect(await storage.loadProverbs(schoolStage: 'lower'), hasLength(15));
      expect(await database.select(database.proverbs).get(), hasLength(30));
      await storage.loadGameQuestions('mirror');
      final generalQuestions = await database
          .select(database.gameQuestions)
          .get();
      expect(generalQuestions, isNotEmpty);
      expect(
        generalQuestions.any((question) => question.gameId == 'proverbs'),
        isFalse,
      );
    },
  );

  test('previously stored question rows remain untouched', () async {
    final database = AppDatabase(executor: NativeDatabase.memory());
    addTearDown(database.close);
    await database.batch((batch) {
      batch.insertAll(
        database.gameQuestions,
        List.generate(
          274,
          (index) => GameQuestionsCompanion.insert(
            id: 'old-$index',
            gameId: index < 10 ? 'proverbs' : 'mirror',
            emotion: 'Alegría',
            schoolStage: 'all',
            prompt: 'Pregunta anterior $index',
            correctAnswer: 'Alegría',
            incorrectAnswersJson: '["Tristeza","Miedo","Asco"]',
            displayOrder: index,
          ),
        ),
      );
    });
    final storage = StorageService(database: database);

    await storage.loadGameQuestions('mirror');
    expect(await storage.loadGameQuestions('proverbs'), isEmpty);

    final allRows = await database.select(database.gameQuestions).get();
    expect(allRows, hasLength(274));
    expect(
      allRows.where((question) => question.gameId == 'proverbs'),
      hasLength(10),
    );
  });
}
